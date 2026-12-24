using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Corz.Extensions.DateTime;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.Logging;
using BitcoinAddress = Hodler.Domain.Portfolios.Models.BitcoinWallets.BitcoinAddress;

namespace Hodler.Application.Portfolios.Services.BitcoinBlockchain;

/// <summary>
/// Reads Bitcoin wallet balances and complete transaction history from an
/// Esplora-compatible REST API (mempool.space by default).
/// </summary>
/// <remarks>
/// Esplora returns at most 25 confirmed transactions per page, so the page count is derived from
/// the address' own <c>tx_count</c> instead of a fixed ceiling: an address with 67k transactions
/// must be paged 2,700 times, otherwise the imported flows would not add up to its balance. When an
/// address exceeds <c>maxTransactionsPerAddress</c> the history is reported as incomplete instead
/// of being silently truncated.
/// </remarks>
public class BitcoinBlockchainService : IBitcoinBlockchainService
{
    private const string DefaultEsploraUrl = "https://mempool.space/api";
    private const int TransactionsPerPage = 25;

    /// <summary>
    /// Default number of on-chain transactions imported per wallet. Public Esplora providers
    /// throttle after roughly 600 page requests, so dust-flooded addresses cannot be imported
    /// individually; the newest transactions are imported and the older net is aggregated from the
    /// on-chain statistics by the portfolio. Raise it (or point <c>esploraUrl</c> at a
    /// self-hosted mempool/Esplora) to import deeper histories.
    /// </summary>
    public const int DefaultMaxTransactionsPerAddress = 2_000;

    private const int MaxHttpAttempts = 4;
    private const int ProgressLogIntervalPages = 100;

    /// <summary>
    /// Upper bound for one HTTP exchange including reading the response body. The resilience
    /// handler's total timeout stops at the response headers, so a provider that stalls mid-body
    /// could otherwise hold the single outbox worker until HttpClient's default timeout expires.
    /// </summary>
    internal static readonly TimeSpan DefaultRequestTimeout = TimeSpan.FromSeconds(30);

    /// <summary>
    /// Delay between consecutive page requests. Public Esplora providers answer
    /// <c>429 Too Many Requests</c> when paged faster than roughly one request per second, and a
    /// complete history needs thousands of pages.
    /// </summary>
    public const int DefaultPageRequestIntervalMilliseconds = 1_000;

    private readonly IHistoricalBitcoinPriceProvider _historicalBitcoinPriceProvider;
    private readonly HttpClient _httpClient;
    private readonly ILogger<BitcoinBlockchainService> _logger;
    private readonly string _esploraUrl;
    private readonly int _maxTransactionsPerAddress;
    private readonly TimeSpan _requestTimeout;
    private readonly TimeSpan _pageRequestInterval;
    private readonly Dictionary<string, EsploraAddressResponse?> _addressStatsByAddress =
        new(StringComparer.Ordinal);
    private DateTimeOffset _lastPageRequestAt = DateTimeOffset.MinValue;

    /// <summary>
    /// Creates an Esplora-backed blockchain service.
    /// </summary>
    /// <param name="httpClient">HTTP client used for Esplora calls.</param>
    /// <param name="logger">Logger for request and pagination diagnostics.</param>
    /// <param name="historicalBitcoinPriceProvider">Historical BTC price provider.</param>
    /// <param name="esploraUrl">Optional Esplora-compatible API base URL, useful for self-hosting and tests.</param>
    /// <param name="maxTransactionsPerAddress">Maximum on-chain transactions imported for one wallet.</param>
    /// <param name="pageRequestIntervalMilliseconds">Minimum delay between page requests; 0 disables throttling.</param>
    /// <param name="requestTimeout">Maximum time for one request including its response body.</param>
    public BitcoinBlockchainService(
        HttpClient httpClient,
        ILogger<BitcoinBlockchainService> logger,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        string? esploraUrl = null,
        int maxTransactionsPerAddress = DefaultMaxTransactionsPerAddress,
        int pageRequestIntervalMilliseconds = DefaultPageRequestIntervalMilliseconds,
        TimeSpan? requestTimeout = null
    )
    {
        _httpClient = httpClient ?? throw new ArgumentNullException(nameof(httpClient));
        _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        _historicalBitcoinPriceProvider =
            historicalBitcoinPriceProvider
            ?? throw new ArgumentNullException(nameof(historicalBitcoinPriceProvider));
        _esploraUrl = string.IsNullOrWhiteSpace(esploraUrl)
            ? DefaultEsploraUrl
            : esploraUrl.TrimEnd('/');

        if (maxTransactionsPerAddress <= 0)
            throw new ArgumentOutOfRangeException(nameof(maxTransactionsPerAddress));

        if (pageRequestIntervalMilliseconds < 0)
            throw new ArgumentOutOfRangeException(nameof(pageRequestIntervalMilliseconds));

        var effectiveRequestTimeout = requestTimeout ?? DefaultRequestTimeout;
        if (effectiveRequestTimeout <= TimeSpan.Zero)
            throw new ArgumentOutOfRangeException(nameof(requestTimeout));

        _maxTransactionsPerAddress = maxTransactionsPerAddress;
        _requestTimeout = effectiveRequestTimeout;
        _pageRequestInterval = TimeSpan.FromMilliseconds(pageRequestIntervalMilliseconds);
    }

    /// <inheritdoc />
    public async Task<BitcoinWalletHistory> GetTransactionsAsync(
        IBitcoinWallet wallet,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(wallet);

        var options = CreateJsonOptions();
        var transactionsByHash = new Dictionary<string, EsploraTransaction>(
            StringComparer.Ordinal
        );
        var isComplete = true;
        long onChainTransactionCount = 0;

        foreach (var address in wallet.Addresses)
        {
            var addressHistory = await FetchAllTransactionsAsync(address, options, cancellationToken);

            isComplete &= addressHistory.IsComplete;
            onChainTransactionCount += addressHistory.OnChainTransactionCount;

            foreach (var transaction in addressHistory.Transactions)
            {
                // The same transaction can appear in one address's mempool page and
                // another address's confirmed page while a block is being indexed.
                // Keep the confirmed version so its block time wins.
                if (
                    !transactionsByHash.TryGetValue(transaction.Txid, out var existing)
                    || (!existing.BitcoinTransactionStatus.Confirmed
                        && transaction.BitcoinTransactionStatus.Confirmed)
                )
                {
                    transactionsByHash[transaction.Txid] = transaction;
                }
            }
        }

        // Reconciling a partial history against the balance would report a bogus mismatch.
        // The domain turns this into an actionable "history too large" failure instead.
        if (transactionsByHash.Count == 0)
        {
            return new BitcoinWalletHistory([], isComplete, onChainTransactionCount);
        }

        _logger.LogDebug(
            "Fetched {TransactionCount} unique transactions across {AddressCount} addresses for wallet {WalletId}",
            transactionsByHash.Count,
            wallet.Addresses.Count,
            wallet.Id.Value
        );

        var transactions = await MapTransactionsAsync(
            wallet,
            transactionsByHash.Values,
            cancellationToken
        );

        return new BitcoinWalletHistory(transactions, isComplete, onChainTransactionCount);
    }

    /// <inheritdoc />
    public async Task<BitcoinAmount> GetCurrentBalanceAsync(
        BitcoinAddresses walletAddresses,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(walletAddresses);

        long totalSatoshis = 0;
        var options = CreateJsonOptions();

        foreach (var address in walletAddresses)
        {
            var stats = await GetAddressStatsAsync(address, options, cancellationToken);

            if (stats is null)
                continue;

            totalSatoshis += CalculateBalance(stats.ChainStatistics);
            totalSatoshis += CalculateBalance(stats.MempoolStatistics);
        }

        return BitcoinAmount.FromSatoshis(totalSatoshis);
    }

    /// <inheritdoc />
    public async Task<BitcoinAddresses> DiscoverAddressesAsync(
        WatchOnlyDescriptor descriptor,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(descriptor);

        var options = CreateJsonOptions();
        var scanned = new HashSet<string>(StringComparer.Ordinal);
        var used = new List<string>();
        var hitAddressLimit = false;

        foreach (var branch in descriptor.Branches)
        {
            var consecutiveUnused = 0;

            for (
                var index = 0;
                consecutiveUnused < WatchOnlyDescriptor.GapLimit
                    && scanned.Count < BitcoinAddresses.MaxAddresses;
                index++
            )
            {
                cancellationToken.ThrowIfCancellationRequested();

                var addressValue = descriptor.DeriveAddress(branch, index);
                if (!scanned.Add(addressValue))
                    continue;

                await ThrottlePageRequestAsync(cancellationToken);
                var stats = await GetAddressStatsAsync(
                    new BitcoinAddress(addressValue),
                    options,
                    cancellationToken
                );
                var transactionCount =
                    (stats?.ChainStatistics?.TxCount ?? 0)
                    + (stats?.MempoolStatistics?.TxCount ?? 0);

                if (transactionCount > 0)
                {
                    used.Add(addressValue);
                    consecutiveUnused = 0;
                }
                else
                {
                    consecutiveUnused++;
                }
            }

            if (
                scanned.Count >= BitcoinAddresses.MaxAddresses
                && consecutiveUnused < WatchOnlyDescriptor.GapLimit
            )
            {
                hitAddressLimit = true;
            }
        }

        if (hitAddressLimit)
        {
            _logger.LogWarning(
                "A watch-only descriptor exceeds the {MaxAddresses}-address import limit; "
                    + "addresses beyond the limit are not tracked",
                BitcoinAddresses.MaxAddresses
            );
        }

        // Only addresses with history need to be queried again by the balance/history import. The
        // gap addresses are re-derived by the next sync, so they do not have to be persisted. The
        // descriptor's first address always stays first so the wallet identity is stable.
        var discovered = new List<string> { descriptor.PrimaryAddress };
        discovered.AddRange(
            used.Where(address =>
                !string.Equals(address, descriptor.PrimaryAddress, StringComparison.Ordinal)
            )
        );

        _logger.LogDebug(
            "Discovered {UsedAddressCount} used addresses across {ScannedAddressCount} scanned "
                + "for a watch-only descriptor",
            used.Count,
            scanned.Count
        );

        return BitcoinAddresses.From(discovered);
    }

    private async Task<AddressHistory> FetchAllTransactionsAsync(
        BitcoinAddress address,
        JsonSerializerOptions options,
        CancellationToken cancellationToken
    )
    {
        var encodedAddress = Uri.EscapeDataString(address.Value);
        var stats = await GetAddressStatsAsync(address, options, cancellationToken);

        // A known address with no chain or mempool activity needs no extra calls. A null stats
        // response (404) is left to the pagination path below so providers that omit an
        // unindexed address' stats still get a chance to return its mempool history.
        if (
            stats is not null
            && (stats.ChainStatistics?.TxCount ?? 0) == 0
            && (stats.MempoolStatistics?.TxCount ?? 0) == 0
        )
        {
            _logger.LogDebug(
                "Fetched {TransactionCount} transactions for a wallet address (complete: {IsComplete})",
                0,
                true
            );

            return new AddressHistory([], true, 0);
        }

        var chainTransactionCount = stats?.ChainStatistics?.TxCount ?? 0;
        var mempoolTransactionCount = stats?.MempoolStatistics?.TxCount ?? 0;
        var onChainTransactionCount = chainTransactionCount + mempoolTransactionCount;

        var result = new List<EsploraTransaction>();

        if (mempoolTransactionCount > 0 || stats is null)
        {
            var mempool = await GetJsonAsync<EsploraTransaction[]>(
                $"{_esploraUrl}/address/{encodedAddress}/txs/mempool",
                options,
                cancellationToken
            );

            if (mempool is { Length: > 0 })
                result.AddRange(mempool);
        }

        // Esplora caps a page at 25 transactions. The page count is derived from the address'
        // own transaction count, and bounded by the import budget so dust-flooded addresses
        // stay inside the provider's rate limit. Without a reported count, page until the chain
        // runs out instead of assuming a single page.
        var rawRequiredPages = stats is not null
            ? chainTransactionCount == 0
                ? 0
                : (int)Math.Ceiling(chainTransactionCount / (double)TransactionsPerPage)
            : int.MaxValue;
        var pageBudget = Math.Max(1, _maxTransactionsPerAddress / TransactionsPerPage);
        var pagesToFetch = Math.Min(rawRequiredPages, pageBudget);
        var boundedByBudget = rawRequiredPages > pageBudget;

        if (boundedByBudget)
        {
            _logger.LogInformation(
                "Wallet address has {TransactionCount} transactions; importing the newest {ImportLimit} and aggregating the rest from the on-chain statistics",
                onChainTransactionCount,
                _maxTransactionsPerAddress
            );
        }

        string? lastSeenTxid = null;
        long chainFetched = 0;
        var pageNumber = 0;
        var reachedEndOfChain = pagesToFetch == 0;

        while (pageNumber < pagesToFetch)
        {
            pageNumber++;

            await ThrottlePageRequestAsync(cancellationToken);

            var requestUri = lastSeenTxid is null
                ? $"{_esploraUrl}/address/{encodedAddress}/txs/chain"
                : $"{_esploraUrl}/address/{encodedAddress}/txs/chain/{lastSeenTxid}";

            var page = await GetJsonAsync<EsploraTransaction[]>(
                requestUri,
                options,
                cancellationToken
            );

            if (page is null || page.Length == 0)
            {
                reachedEndOfChain = true;
                break;
            }

            result.AddRange(page);
            chainFetched += page.Length;

            if (pageNumber % ProgressLogIntervalPages == 0)
            {
                _logger.LogInformation(
                    "Importing wallet history: {Fetched}/{Expected} transactions after {PageNumber} pages",
                    chainFetched,
                    chainTransactionCount,
                    pageNumber
                );
            }

            if (page.Length < TransactionsPerPage)
            {
                reachedEndOfChain = true;
                break;
            }

            lastSeenTxid = page[^1].Txid;
        }

        var isComplete =
            reachedEndOfChain
            || (chainTransactionCount > 0 && chainFetched >= chainTransactionCount);

        _logger.LogDebug(
            "Fetched {TransactionCount} transactions for a wallet address (complete: {IsComplete})",
            result.Count,
            isComplete
        );

        return new AddressHistory(result, isComplete, onChainTransactionCount);
    }

    private async Task ThrottlePageRequestAsync(CancellationToken cancellationToken)
    {
        if (_pageRequestInterval <= TimeSpan.Zero)
            return;

        var elapsed = DateTimeOffset.UtcNow - _lastPageRequestAt;

        if (elapsed < _pageRequestInterval)
        {
            await Task.Delay(_pageRequestInterval - elapsed, cancellationToken);
        }

        _lastPageRequestAt = DateTimeOffset.UtcNow;
    }

    private async Task<List<BlockchainTransaction>> MapTransactionsAsync(
        IBitcoinWallet wallet,
        IEnumerable<EsploraTransaction> transactions,
        CancellationToken cancellationToken
    )
    {
        var walletAddresses = wallet
            .Addresses.Select(address => address.Value)
            .ToHashSet(StringComparer.Ordinal);
        var items = transactions
            .Select(transaction => new
            {
                Transaction = transaction,
                Timestamp = ResolveTimestamp(transaction.BitcoinTransactionStatus),
            })
            .OrderByDescending(item => item.Timestamp)
            .ToList();

        if (items.Count == 0)
            return [];

        var priceByDate = await RetrievePricesAsync(
            items.Select(item => item.Timestamp.ToDate()).Distinct().ToList(),
            cancellationToken
        );

        var result = new List<BlockchainTransaction>(items.Count);
        var transactionSource = TransactionSource.FromWallet(wallet.Id, wallet.WalletName.Value);

        foreach (var item in items)
        {
            var transaction = item.Transaction;
            var btcPriceOnTxDate = priceByDate[item.Timestamp.ToDate()];

            var receivedAmount = transaction
                .Vout.Where(output =>
                    output.ScriptpubkeyAddress is not null
                    && walletAddresses.Contains(output.ScriptpubkeyAddress)
                )
                .Sum(output => output.Value);

            var sentAmount = transaction
                .Vin.Where(input =>
                    input.Prevout?.ScriptpubkeyAddress is not null
                    && walletAddresses.Contains(input.Prevout.ScriptpubkeyAddress)
                )
                .Sum(input => input.Prevout!.Value);

            var netAmount = receivedAmount - sentAmount;
            var bitcoinAmount = BitcoinAmount.FromSatoshis(netAmount);
            var networkFee = BitcoinAmount.FromSatoshis(transaction.Fee);
            var isReceived = receivedAmount > sentAmount;
            var transactionType = isReceived ? TransactionType.Received : TransactionType.Sent;

            var fromAddress = ResolveFromAddress(transaction, walletAddresses, wallet, isReceived);
            var toAddress = ResolveToAddress(transaction, walletAddresses, wallet, isReceived);

            var blockchainTransactionStatus = transaction.BitcoinTransactionStatus.Confirmed
                ? BlockchainTransactionStatus.Confirmed
                : BlockchainTransactionStatus.Pending;

            var fiatValue = bitcoinAmount.Amount * btcPriceOnTxDate.Price;

            result.Add(
                new BlockchainTransaction(
                    TransactionHash: new TransactionHash(transaction.Txid),
                    Status: blockchainTransactionStatus,
                    FromAddress: new BitcoinAddress(fromAddress),
                    ToAddress: new BitcoinAddress(toAddress),
                    FiatFee: networkFee * btcPriceOnTxDate.Price,
                    BitcoinWalletId: wallet.Id,
                    PortfolioId: wallet.PortfolioId,
                    TransactionId: new TransactionId(Guid.NewGuid()),
                    Type: transactionType,
                    FiatAmountInUsd: fiatValue,
                    BtcAmount: bitcoinAmount,
                    Timestamp: item.Timestamp,
                    MarketPriceInUsd: btcPriceOnTxDate.Price,
                    TransactionSource: transactionSource,
                    FiatAmountInDisplayCurrency: fiatValue,
                    TransactionFee: networkFee,
                    Note: null
                )
            );
        }

        return result;
    }

    /// <summary>
    /// Resolves the BTC price of every transaction date with a bounded number of provider calls.
    /// Long histories span thousands of dates, so a per-date fallback loop would issue thousands of
    /// requests; missing dates are retried by calendar year and finally valued at zero.
    /// </summary>
    private async Task<Dictionary<DateOnly, IBitcoinPrice>> RetrievePricesAsync(
        IReadOnlyCollection<DateOnly> dates,
        CancellationToken cancellationToken
    )
    {
        var priceByDate = new Dictionary<DateOnly, IBitcoinPrice>();
        var orderedDates = dates.OrderBy(date => date).ToList();
        var earliest = orderedDates[0];
        var latest = orderedDates[^1];

        var bulkSucceeded = await TryFillPricesAsync(
            earliest,
            latest,
            priceByDate,
            cancellationToken
        );

        // The bulk call can return nothing when the whole range predates the price source.
        // Retry year by year, stopping after a few consecutive failures.
        if (!bulkSucceeded)
        {
            var consecutiveFailures = 0;

            for (
                var chunkStart = earliest;
                chunkStart <= latest && consecutiveFailures < 3;
                chunkStart = chunkStart.AddYears(1)
            )
            {
                var chunkEnd = chunkStart.AddYears(1).AddDays(-1);
                if (chunkEnd > latest)
                    chunkEnd = latest;

                var chunkSucceeded = await TryFillPricesAsync(
                    chunkStart,
                    chunkEnd,
                    priceByDate,
                    cancellationToken
                );

                consecutiveFailures = chunkSucceeded ? 0 : consecutiveFailures + 1;
            }
        }

        foreach (var date in orderedDates)
        {
            if (priceByDate.ContainsKey(date))
                continue;

            // No price exists for the date (or the provider is unavailable). Store the
            // transaction with a zero fiat value instead of calling the provider once per date.
            priceByDate[date] = new BitcoinPrice(
                date,
                FiatCurrency.UsDollar,
                new FiatAmount(0, FiatCurrency.UsDollar)
            );
        }

        return priceByDate;
    }

    private async Task<bool> TryFillPricesAsync(
        DateOnly startDate,
        DateOnly endDate,
        Dictionary<DateOnly, IBitcoinPrice> priceByDate,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var prices = await _historicalBitcoinPriceProvider.GetHistoricalPriceOfDateIntervalAsync(
                FiatCurrency.UsDollar,
                startDate,
                endDate,
                cancellationToken
            );

            foreach (var price in prices)
                priceByDate[price.Key] = price.Value;

            return prices.Count > 0;
        }
        catch (Exception exception) when (!cancellationToken.IsCancellationRequested)
        {
            _logger.LogWarning(
                exception,
                "Failed to fetch the historical price range {StartDate}..{EndDate}",
                startDate,
                endDate
            );

            return false;
        }
    }

    private static string ResolveFromAddress(
        EsploraTransaction transaction,
        IReadOnlySet<string> walletAddresses,
        IBitcoinWallet wallet,
        bool isReceived
    )
    {
        if (isReceived)
        {
            return transaction
                    .Vin.Select(input => input.Prevout?.ScriptpubkeyAddress)
                    .FirstOrDefault(address =>
                        !string.IsNullOrWhiteSpace(address) && !walletAddresses.Contains(address)
                    )
                ?? wallet.Addresses.Primary.Value;
        }

        return transaction
                .Vin.Select(input => input.Prevout?.ScriptpubkeyAddress)
                .FirstOrDefault(address =>
                    !string.IsNullOrWhiteSpace(address) && walletAddresses.Contains(address)
                )
            ?? wallet.Addresses.Primary.Value;
    }

    private static string ResolveToAddress(
        EsploraTransaction transaction,
        IReadOnlySet<string> walletAddresses,
        IBitcoinWallet wallet,
        bool isReceived
    )
    {
        if (isReceived)
        {
            return transaction
                    .Vout.Select(output => output.ScriptpubkeyAddress)
                    .FirstOrDefault(address =>
                        !string.IsNullOrWhiteSpace(address) && walletAddresses.Contains(address)
                    )
                ?? wallet.Addresses.Primary.Value;
        }

        return transaction
                .Vout.Select(output => output.ScriptpubkeyAddress)
                .FirstOrDefault(address =>
                    !string.IsNullOrWhiteSpace(address) && !walletAddresses.Contains(address)
                )
            ?? wallet.Addresses.Primary.Value;
    }

    private static DateTimeOffset ResolveTimestamp(BitcoinTransactionStatus status)
    {
        // Unconfirmed transactions have block_time = 0. Using it would place every pending
        // transaction in 1970; use the current time until the wallet is synced again after
        // confirmation and the block time becomes available.
        return status.Confirmed && status.BlockTime > 0
            ? DateTimeOffset.FromUnixTimeSeconds(status.BlockTime)
            : DateTimeOffset.UtcNow;
    }

    private async Task<EsploraAddressResponse?> GetAddressStatsAsync(
        BitcoinAddress address,
        JsonSerializerOptions options,
        CancellationToken cancellationToken
    )
    {
        // Discovery, balance and history ask for the same address statistics during one wallet
        // import. The service is scoped to that import, so memoizing the response removes two
        // redundant HTTP calls per address without carrying stale data between syncs.
        if (_addressStatsByAddress.TryGetValue(address.Value, out var cached))
            return cached;

        var requestUri = $"{_esploraUrl}/address/{Uri.EscapeDataString(address.Value)}";
        var stats = await GetJsonAsync<EsploraAddressResponse>(
            requestUri,
            options,
            cancellationToken
        );

        _addressStatsByAddress[address.Value] = stats;
        return stats;
    }

    private async Task<T?> GetJsonAsync<T>(
        string requestUri,
        JsonSerializerOptions options,
        CancellationToken cancellationToken
    )
    {
        for (var attempt = 1; ; attempt++)
        {
            using var timeoutCts = CancellationTokenSource.CreateLinkedTokenSource(
                cancellationToken
            );
            timeoutCts.CancelAfter(_requestTimeout);

            try
            {
                using var response = await _httpClient.GetAsync(
                    requestUri,
                    HttpCompletionOption.ResponseHeadersRead,
                    timeoutCts.Token
                );

                if (response.StatusCode == HttpStatusCode.NotFound)
                    return default;

                if (attempt >= MaxHttpAttempts || !IsTransient(response.StatusCode))
                {
                    response.EnsureSuccessStatusCode();

                    return await response.Content.ReadFromJsonAsync<T>(
                        options,
                        timeoutCts.Token
                    );
                }

                var delay = GetRetryDelay(response, attempt);

                _logger.LogWarning(
                    "Blockchain API returned {StatusCode}; retrying in {Delay} (attempt {Attempt}/{MaxAttempts})",
                    (int)response.StatusCode,
                    delay,
                    attempt,
                    MaxHttpAttempts
                );

                await Task.Delay(delay, cancellationToken);
            }
            catch (OperationCanceledException) when (!cancellationToken.IsCancellationRequested)
            {
                var exception = new TimeoutException(
                    $"The blockchain provider did not complete the request within {_requestTimeout}."
                );

                if (attempt >= MaxHttpAttempts)
                    throw exception;

                var delay = GetTimeoutRetryDelay(attempt);

                _logger.LogWarning(
                    "Blockchain API request timed out after {Timeout}; retrying in {Delay} (attempt {Attempt}/{MaxAttempts})",
                    _requestTimeout,
                    delay,
                    attempt,
                    MaxHttpAttempts
                );

                await Task.Delay(delay, cancellationToken);
            }
        }
    }

    private static TimeSpan GetTimeoutRetryDelay(int attempt) =>
        attempt switch
        {
            1 => TimeSpan.FromSeconds(2),
            2 => TimeSpan.FromSeconds(8),
            _ => TimeSpan.FromSeconds(20),
        };

    private static bool IsTransient(HttpStatusCode statusCode) =>
        statusCode
            is HttpStatusCode.TooManyRequests
                or HttpStatusCode.RequestTimeout
                or HttpStatusCode.InternalServerError
                or HttpStatusCode.BadGateway
                or HttpStatusCode.ServiceUnavailable
                or HttpStatusCode.GatewayTimeout;

    private static TimeSpan GetRetryDelay(HttpResponseMessage response, int attempt)
    {
        var retryAfter = response.Headers.RetryAfter;

        if (retryAfter?.Delta is { } delta)
            return delta;

        if (retryAfter?.Date is { } date)
        {
            var wait = date - DateTimeOffset.UtcNow;
            if (wait > TimeSpan.Zero)
                return wait;
        }

        // 2s, 8s, 20s. Rate-limit windows need a real pause, not a token delay.
        return attempt switch
        {
            1 => TimeSpan.FromSeconds(2),
            2 => TimeSpan.FromSeconds(8),
            _ => TimeSpan.FromSeconds(20),
        };
    }

    private static long CalculateBalance(EsploraAddressStatistics? statistics) =>
        statistics is null ? 0 : statistics.FundedTxoSum - statistics.SpentTxoSum;

    private static JsonSerializerOptions CreateJsonOptions() =>
        new()
        {
            PropertyNameCaseInsensitive = true,
            Converters = { new ScriptpubkeyTypeConverter() },
        };

    private sealed record AddressHistory(
        List<EsploraTransaction> Transactions,
        bool IsComplete,
        long OnChainTransactionCount
    );
}
