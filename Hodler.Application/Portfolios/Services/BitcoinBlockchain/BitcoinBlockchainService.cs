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
/// Reads Bitcoin wallet balances and complete transaction history from Blockstream's
/// public Esplora API.
/// </summary>
/// <remarks>
/// Blockstream returns at most 25 confirmed transactions per page. This service follows the
/// <c>txs/chain/{last_seen_txid}</c> pagination until the history is exhausted, includes the
/// mempool page, and merges transactions that touch more than one wallet address.
/// </remarks>
public class BitcoinBlockchainService : IBitcoinBlockchainService
{
    private const string DefaultBlockstreamUrl = "https://blockstream.info/api";

    // Defensive ceiling: 25 * 400 = 10,000 transactions per address. Keeps a malformed
    // response from turning into an infinite pagination loop.
    private const int MaxPagesPerAddress = 400;

    private readonly IHistoricalBitcoinPriceProvider _historicalBitcoinPriceProvider;
    private readonly HttpClient _httpClient;
    private readonly ILogger<BitcoinBlockchainService> _logger;
    private readonly string _blockstreamUrl;

    /// <summary>
    /// Creates a Blockstream-backed blockchain service.
    /// </summary>
    /// <param name="httpClient">HTTP client used for Blockstream calls.</param>
    /// <param name="logger">Logger for request and pagination diagnostics.</param>
    /// <param name="historicalBitcoinPriceProvider">Historical BTC price provider.</param>
    /// <param name="blockstreamUrl">Optional Blockstream-compatible API base URL, useful for self-hosting and tests.</param>
    public BitcoinBlockchainService(
        HttpClient httpClient,
        ILogger<BitcoinBlockchainService> logger,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        string? blockstreamUrl = null
    )
    {
        _httpClient = httpClient ?? throw new ArgumentNullException(nameof(httpClient));
        _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        _historicalBitcoinPriceProvider =
            historicalBitcoinPriceProvider
            ?? throw new ArgumentNullException(nameof(historicalBitcoinPriceProvider));
        _blockstreamUrl = string.IsNullOrWhiteSpace(blockstreamUrl)
            ? DefaultBlockstreamUrl
            : blockstreamUrl.TrimEnd('/');
    }

    /// <inheritdoc />
    public async Task<IReadOnlyCollection<BlockchainTransaction>> GetTransactionsAsync(
        IBitcoinWallet wallet,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(wallet);

        var options = CreateJsonOptions();
        var transactionsByHash = new Dictionary<string, BlockstreamAddressTransactionsResponse>(
            StringComparer.Ordinal
        );

        foreach (var address in wallet.Addresses)
        {
            var addressTransactions = await FetchAllTransactionsAsync(address, options, cancellationToken);

            foreach (var transaction in addressTransactions)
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

        if (transactionsByHash.Count == 0)
            return [];

        _logger.LogDebug(
            "Fetched {TransactionCount} unique transactions across {AddressCount} addresses for wallet {WalletId}",
            transactionsByHash.Count,
            wallet.Addresses.Count,
            wallet.Id.Value
        );

        return await MapTransactionsAsync(wallet, transactionsByHash.Values, cancellationToken);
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

    private async Task<List<BlockstreamAddressTransactionsResponse>> FetchAllTransactionsAsync(
        BitcoinAddress address,
        JsonSerializerOptions options,
        CancellationToken cancellationToken
    )
    {
        var result = new List<BlockstreamAddressTransactionsResponse>();
        var encodedAddress = Uri.EscapeDataString(address.Value);

        var mempool = await GetJsonAsync<BlockstreamAddressTransactionsResponse[]>(
            $"{_blockstreamUrl}/address/{encodedAddress}/txs/mempool",
            options,
            cancellationToken
        );

        if (mempool is { Length: > 0 })
            result.AddRange(mempool);

        string? lastSeenTxid = null;
        int? pageSize = null;
        var pageNumber = 0;
        var paginationComplete = false;

        while (pageNumber++ < MaxPagesPerAddress)
        {
            var requestUri = lastSeenTxid is null
                ? $"{_blockstreamUrl}/address/{encodedAddress}/txs/chain"
                : $"{_blockstreamUrl}/address/{encodedAddress}/txs/chain/{lastSeenTxid}";

            var page = await GetJsonAsync<BlockstreamAddressTransactionsResponse[]>(
                requestUri,
                options,
                cancellationToken
            );

            if (page is null || page.Length == 0)
            {
                paginationComplete = true;
                break;
            }

            result.AddRange(page);
            pageSize ??= page.Length;

            if (page.Length < pageSize)
            {
                paginationComplete = true;
                break;
            }

            lastSeenTxid = page[^1].Txid;
        }

        if (!paginationComplete)
        {
            _logger.LogWarning(
                "Stopped paginating address {Address} after {PageCount} pages",
                address,
                MaxPagesPerAddress
            );
        }

        _logger.LogDebug(
            "Fetched {TransactionCount} transactions for address {Address}",
            result.Count,
            address
        );

        return result;
    }

    private async Task<List<BlockchainTransaction>> MapTransactionsAsync(
        IBitcoinWallet wallet,
        IEnumerable<BlockstreamAddressTransactionsResponse> transactions,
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

    private async Task<Dictionary<DateOnly, IBitcoinPrice>> RetrievePricesAsync(
        IReadOnlyCollection<DateOnly> dates,
        CancellationToken cancellationToken
    )
    {
        var priceByDate = new Dictionary<DateOnly, IBitcoinPrice>();

        try
        {
            // One range call is much cheaper than one call per transaction date.
            var prices = await _historicalBitcoinPriceProvider.GetHistoricalPriceOfDateIntervalAsync(
                FiatCurrency.UsDollar,
                dates.Min(),
                dates.Max(),
                cancellationToken
            );

            foreach (var price in prices)
                priceByDate[price.Key] = price.Value;
        }
        catch (Exception exception) when (!cancellationToken.IsCancellationRequested)
        {
            _logger.LogWarning(
                exception,
                "Failed to fetch the historical price range {StartDate}..{EndDate}; falling back to per-date lookups",
                dates.Min(),
                dates.Max()
            );
        }

        foreach (var date in dates)
        {
            if (priceByDate.ContainsKey(date))
                continue;

            try
            {
                priceByDate[date] = await _historicalBitcoinPriceProvider
                    .GetHistoricalPriceOnDateAsync(FiatCurrency.UsDollar, date, cancellationToken);
            }
            catch (Exception exception) when (!cancellationToken.IsCancellationRequested)
            {
                // Pending transactions are timestampled with UtcNow, and the price for
                // today (or a very old date) may not exist yet. Keep the transaction
                // with a zero USD value instead of failing the whole wallet sync.
                _logger.LogWarning(
                    exception,
                    "No historical Bitcoin price for {Date}; storing the transaction without a fiat value",
                    date
                );
                priceByDate[date] = new BitcoinPrice(
                    date,
                    FiatCurrency.UsDollar,
                    new FiatAmount(0, FiatCurrency.UsDollar)
                );
            }
        }

        return priceByDate;
    }

    private static string ResolveFromAddress(
        BlockstreamAddressTransactionsResponse transaction,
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
        BlockstreamAddressTransactionsResponse transaction,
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

    private async Task<BlockstreamAddressResponse?> GetAddressStatsAsync(
        BitcoinAddress address,
        JsonSerializerOptions options,
        CancellationToken cancellationToken
    )
    {
        var requestUri = $"{_blockstreamUrl}/address/{Uri.EscapeDataString(address.Value)}";
        return await GetJsonAsync<BlockstreamAddressResponse>(requestUri, options, cancellationToken);
    }

    private async Task<T?> GetJsonAsync<T>(
        string requestUri,
        JsonSerializerOptions options,
        CancellationToken cancellationToken
    )
    {
        using var response = await _httpClient.GetAsync(requestUri, cancellationToken);

        if (response.StatusCode == HttpStatusCode.NotFound)
            return default;

        response.EnsureSuccessStatusCode();

        return await response.Content.ReadFromJsonAsync<T>(options, cancellationToken);
    }

    private static long CalculateBalance(BlockstreamBitcoinStatistics? statistics) =>
        statistics is null ? 0 : statistics.FundedTxoSum - statistics.SpentTxoSum;

    private static JsonSerializerOptions CreateJsonOptions() =>
        new()
        {
            PropertyNameCaseInsensitive = true,
            Converters = { new ScriptpubkeyTypeConverter() },
        };
}
