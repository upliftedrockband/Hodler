using Corz.Extensions.DateTime;
using Corz.Extensions.Enumeration;
using CryptoExchange.Net.Authentication;
using Hodler.Domain.BitcoinPrices.Failures;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Kraken.Net.Enums;
using Kraken.Net.Interfaces.Clients;
using Kraken.Net.Objects.Models;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Kraken;

public class KrakenApiClient : IKrakenApiClient
{
    /// <summary>Kraken returns at most 50 ledger entries per request.</summary>
    internal const int LedgerPageSize = 50;

    /// <summary>
    /// Offset pagination has no reliable total, so a misbehaving response could keep
    /// the loop alive forever. 10,000 pages is 500,000 ledger entries, far above any
    /// realistic account, and failing loudly beats hanging the whole sync.
    /// </summary>
    internal const int MaxLedgerPages = 10_000;

    private readonly IKrakenRestClient _krakenRestClient;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public KrakenApiClient(
        IUserSettingsQueryService userSettingsQueryService,
        IKrakenRestClient krakenRestClient
    )
    {
        _userSettingsQueryService = userSettingsQueryService;
        _krakenRestClient = krakenRestClient;
    }

    /// <summary>
    /// A sync is always explicitly requested by the user (connect or the sync button),
    /// so it must go to Kraken every time. The old 60-minute read-through cache turned a
    /// resync into a no-op that returned stale trades and survived credential changes.
    /// </summary>
    public async Task<IReadOnlyCollection<TransactionInfo>> GetTransactionsAsync(
        UserId userId,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        await InitKrakenApiCredentialsAsync(userId, cancellationToken);
        var ledgerEntries = await LoadKrakenLedgerEntriesAsync(cancellationToken);

        return ProcessLedgerInfoEntries(ledgerEntries);
    }

    private async Task<List<KrakenLedgerEntry>> LoadKrakenLedgerEntriesAsync(CancellationToken cancellationToken)
    {
        var ledgerEntries = new Dictionary<string, KrakenLedgerEntry>(StringComparer.Ordinal);
        var offset = 0;

        for (var pageNumber = 0; ; pageNumber++)
        {
            if (pageNumber >= MaxLedgerPages)
            {
                throw new ApplicationException(
                    $"The Kraken ledger has more than {MaxLedgerPages * LedgerPageSize} entries and cannot be imported in one sync."
                );
            }

            var ledgerInfoPage = await _krakenRestClient.SpotApi.Account
                .GetLedgerInfoAsync(resultOffset: offset, ct: cancellationToken);

            if (!ledgerInfoPage.Success)
                throw new ApplicationException(ledgerInfoPage.Error?.Message ?? "Unknown error");

            var entries = ledgerInfoPage.Data?.Ledger;

            if (entries is null || entries.Count == 0)
                break;

            // Offset paging can repeat an entry when a new ledger row arrives between
            // two requests; the ledger id is the stable key.
            foreach (var entry in entries)
                ledgerEntries[entry.Key] = entry.Value;

            if (entries.Count < LedgerPageSize)
                break;

            offset += LedgerPageSize;
        }

        return ledgerEntries.Values.ToList();
    }

    private async Task InitKrakenApiCredentialsAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, ApiKeyName.Kraken, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure(ApiKeyName.Kraken.GetDescription()));

        var apiCredentials = new ApiCredentials(apiKey.Value, apiKey.Secret!);

        _krakenRestClient.SetApiCredentials(apiCredentials);
    }

    internal static List<TransactionInfo> ProcessLedgerInfoEntries(List<KrakenLedgerEntry> ledgerEntries)
    {
        var transactions = ledgerEntries
            .Where(x => x.Type is LedgerEntryType.Spend or LedgerEntryType.Receive)
            .GroupBy(x => x.ReferenceId)
            .Select(x =>
            {
                var spendingEntry = x.FirstOrDefault(y => y.Type is LedgerEntryType.Spend);
                var receivingEntry = x.FirstOrDefault(y => y.Type is LedgerEntryType.Receive);

                if (IsInvalidBitcoinTransaction(spendingEntry, receivingEntry))
                    return null;

                var transactionType = receivingEntry!.Asset.Contains("XBT")
                    ? TransactionType.Buy
                    : TransactionType.Sell;

                // The fiat side is the spend entry for a buy and the receive entry for a
                // sell. Crypto-to-crypto pairs have no fiat side and cannot be valued.
                var fiatEntry = transactionType == TransactionType.Buy ? spendingEntry! : receivingEntry;
                if (!TryGetFiatCurrency(fiatEntry, out var fiatCurrency))
                    return null;

                var bitcoinEntry = transactionType == TransactionType.Buy ? receivingEntry : spendingEntry!;

                // Kraken reports spend quantities as negative. FiatAmount keeps the sign,
                // so a buy in the user's display currency would otherwise be stored as a
                // negative investment and corrupt net invested / ROI.
                var fiatAmount = new FiatAmount(Math.Abs(fiatEntry.Quantity), fiatCurrency);
                var bitcoinAmount = new BitcoinAmount(bitcoinEntry.Quantity);
                var marketPrice = new FiatAmount(
                    fiatAmount.Amount / bitcoinAmount.Amount,
                    fiatCurrency
                );

                return new TransactionInfo(
                    new TransactionId(Guid.NewGuid()),
                    transactionType,
                    fiatAmount,
                    bitcoinAmount,
                    marketPrice,
                    spendingEntry!.Timestamp.ToDateTimeOffset().ToUniversalTime(),
                    TransactionSource.FromExchange(CryptoExchangeName.Kraken)
                );
            });

        return transactions
            .Where(x => x != null)
            .ToList()!;
    }

    private static bool TryGetFiatCurrency(KrakenLedgerEntry fiatEntry, out FiatCurrency fiatCurrency)
    {
        // Kraken's legacy asset names prefix fiat with Z (ZEUR, ZUSD, ZGBP), and a
        // balance sub-account can add a suffix (EUR.HOLD). Stripping a fixed three
        // characters used to turn ZEUR into the unknown ticker "ZEU".
        var asset = fiatEntry.Asset.Split('.')[0].ToUpperInvariant();

        if (asset.Length == 4 && asset[0] == 'Z')
            asset = asset[1..];

        try
        {
            fiatCurrency = FiatCurrency.GetByTicker(asset);
            return true;
        }
        catch (ArgumentOutOfRangeException)
        {
            fiatCurrency = FiatCurrency.UsDollar;
            return false;
        }
    }

    private static bool IsInvalidBitcoinTransaction(KrakenLedgerEntry? spendingEntry, KrakenLedgerEntry? receivingEntry) =>
        spendingEntry is null
        || receivingEntry is null
        || (!spendingEntry.Asset.Contains("XBT") && !receivingEntry.Asset.Contains("XBT"));
}
