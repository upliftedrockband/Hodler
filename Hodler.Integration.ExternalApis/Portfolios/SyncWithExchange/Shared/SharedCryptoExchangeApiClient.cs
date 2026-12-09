using CryptoClients.Net.Interfaces;
using CryptoExchange.Net.SharedApis;
using Hodler.Domain.BitcoinPrices.Failures;
using Hodler.Domain.CryptoExchanges.Failures;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Shared;

/// <summary>
/// Imports a Bitcoin trade history through the exchange-agnostic
/// CryptoClients.Net shared API. Every exchange that does not need a bespoke
/// ledger import (everything except BitPanda and Kraken) uses this client.
/// </summary>
/// <remarks>
/// The shared API exposes spot symbols and the authenticated user trades of one
/// symbol. Hodler is a Bitcoin tracker, so only pairs whose counter asset is a
/// supported fiat currency or a fiat-pegged stablecoin are imported. A
/// crypto-to-crypto pair (for example BTC/ETH) has no fiat side, so its price
/// cannot be stated in the portfolio's display currency and the trade is
/// skipped; an exchange whose Bitcoin balance was built mostly through crypto
/// pairs is therefore under-reported until those trades are added manually.
///
/// The import covers everything the exchange's API exposes. Some exchanges cap
/// how far back their trade history goes (Bitget keeps roughly three months, for
/// example), so a long-held account can still be missing older trades; the
/// exchange provides no way to read them.
/// </remarks>
public class SharedCryptoExchangeApiClient : ISyncTransactionsApiClient
{
    /// <summary>
    /// A runaway page token would otherwise keep a single sync alive forever.
    /// 10,000 pages is far above any realistic trade history.
    /// </summary>
    internal const int MaxPagesPerSymbol = 10_000;

    /// <summary>
    /// Crypto assets that are pegged to a fiat currency. A trade priced in one of
    /// these is valued as if it were the pegged fiat currency.
    /// </summary>
    internal static readonly IReadOnlyDictionary<string, FiatCurrency> StablecoinPegs =
        new Dictionary<string, FiatCurrency>(StringComparer.OrdinalIgnoreCase)
        {
            ["USDT"] = FiatCurrency.UsDollar,
            ["USDC"] = FiatCurrency.UsDollar,
            ["BUSD"] = FiatCurrency.UsDollar,
            ["FDUSD"] = FiatCurrency.UsDollar,
            ["TUSD"] = FiatCurrency.UsDollar,
            ["DAI"] = FiatCurrency.UsDollar,
            ["USDP"] = FiatCurrency.UsDollar,
            ["PYUSD"] = FiatCurrency.UsDollar,
            ["USD1"] = FiatCurrency.UsDollar,
            ["USDS"] = FiatCurrency.UsDollar,
            ["RLUSD"] = FiatCurrency.UsDollar,
            ["USDQ"] = FiatCurrency.UsDollar,
            ["USDR"] = FiatCurrency.UsDollar,
            ["USDE"] = FiatCurrency.UsDollar,
            ["USDD"] = FiatCurrency.UsDollar,
            ["GUSD"] = FiatCurrency.UsDollar,
            ["LUSD"] = FiatCurrency.UsDollar,
            ["XUSD"] = FiatCurrency.UsDollar,
            ["AUSD"] = FiatCurrency.UsDollar,
            ["USDG"] = FiatCurrency.UsDollar,
            ["USDJ"] = FiatCurrency.UsDollar,
            ["FIDD"] = FiatCurrency.UsDollar,
            ["SOFID"] = FiatCurrency.UsDollar,
            ["EURC"] = FiatCurrency.Euro,
            ["EURCV"] = FiatCurrency.Euro,
            ["EUROP"] = FiatCurrency.Euro,
            ["EURT"] = FiatCurrency.Euro,
            ["EURS"] = FiatCurrency.Euro,
            ["EURI"] = FiatCurrency.Euro,
            ["AEUR"] = FiatCurrency.Euro,
        };

    /// <summary>
    /// Counter assets Hodler can value. Used to probe an exchange whose symbol
    /// listing is unavailable through the shared API.
    /// </summary>
    internal static readonly IReadOnlyList<string> FallbackAssets =
    [
        "USD",
        "EUR",
        "GBP",
        "CHF",
        "TRY",
        "PLN",
        "HUF",
        "CZK",
        "NOK",
        "RON",
        "SEK",
        "DKK",
        "USDT",
        "USDC",
        "BUSD",
        "FDUSD",
        "TUSD",
        "DAI",
        "USDP",
        "PYUSD",
        "USD1",
        "USDS",
        "RLUSD",
        "EURC",
    ];

    private readonly CryptoExchangeInfo _exchange;
    private readonly IExchangeRestClient _restClient;
    private readonly ILogger<SharedCryptoExchangeApiClient> _logger;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public SharedCryptoExchangeApiClient(
        CryptoExchangeInfo exchange,
        IUserSettingsQueryService userSettingsQueryService,
        IExchangeRestClient restClient,
        ILogger<SharedCryptoExchangeApiClient> logger
    )
    {
        ArgumentNullException.ThrowIfNull(exchange);

        _exchange = exchange;
        _userSettingsQueryService = userSettingsQueryService;
        _restClient = restClient;
        _logger = logger;
    }

    public async Task<IReadOnlyCollection<TransactionInfo>> GetTransactionsAsync(
        UserId userId,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        // The shared spot API cannot read these exchanges' trade history, so a
        // stored credential (or a request from an older client) fails with a
        // readable failure instead of an empty import or a library error.
        if (!_exchange.IsSupported)
            throw DomainException.CreateFrom(
                new CryptoExchangeNotSupportedFailure(_exchange.DisplayName)
            );

        await AuthenticateAsync(userId, cancellationToken);

        var orderClient = _restClient.GetSpotOrderClient(_exchange.LibraryName)
            ?? throw new ApplicationException(
                $"{_exchange.DisplayName} does not expose a spot trade history through CryptoClients."
            );

        if (!orderClient.GetSpotUserTradesOptions.Supported)
        {
            throw new ApplicationException(
                $"{_exchange.DisplayName} does not expose a spot trade history through CryptoClients."
            );
        }

        var (symbols, reliableListing) = await ResolveBitcoinSymbolsAsync(cancellationToken);

        if (symbols.Count == 0)
        {
            _logger.LogInformation(
                "No valueable Bitcoin pair was found for {Exchange}.",
                _exchange.DisplayName
            );
            return [];
        }

        var trades = new Dictionary<string, TransactionInfo>(StringComparer.Ordinal);
        var successfulSymbols = 0;
        Exception? firstFailure = null;

        foreach (var symbol in symbols)
        {
            var (symbolTrades, error) = await LoadTradesAsync(
                orderClient,
                symbol,
                reliableListing,
                cancellationToken
            );

            if (error is not null && firstFailure is null)
                firstFailure = error;
            if (error is null)
                successfulSymbols++;

            foreach (var trade in symbolTrades)
            {
                var transaction = MapTrade(_exchange.Name, symbol, trade);
                if (transaction is null)
                    continue;

                trades[BuildTradeKey(symbol, trade)] = transaction;
            }
        }

        // When the symbol listing was reliable every probe targets a real pair, so
        // a failure is an actual problem (permissions, rate limit, outage). When we
        // had to guess pair names, individual misses are expected; only throw if
        // every single probe failed, which points at a credential problem.
        if (reliableListing && firstFailure is not null)
            throw firstFailure;

        if (!reliableListing && successfulSymbols == 0 && firstFailure is not null)
            throw firstFailure;

        return trades.Values.ToList();
    }

    private async Task AuthenticateAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(
            userId,
            _exchange.ApiKeyName,
            cancellationToken
        );

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure(_exchange.DisplayName));

        _restClient.SetApiCredentials(
            _exchange.LibraryName,
            apiKey.Value,
            apiKey.Secret ?? string.Empty,
            string.IsNullOrWhiteSpace(apiKey.Passphrase) ? null : apiKey.Passphrase
        );
    }

    /// <summary>
    /// Lists the exchange's Bitcoin pairs that have a valueable counter asset.
    /// The shared symbol listing is preferred; some exchange integrations cannot
    /// return it, so those fall back to probing a fixed set of quote assets.
    /// </summary>
    private async Task<(IReadOnlyList<SharedSymbol> Symbols, bool ReliableListing)> ResolveBitcoinSymbolsAsync(
        CancellationToken cancellationToken
    )
    {
        try
        {
            var result = await _restClient.GetSpotSymbolsAsync(
                _exchange.LibraryName,
                new GetSymbolsRequest(TradingMode.Spot),
                cancellationToken
            );

            if (result.Success && result.Data is { Length: > 0 })
            {
                var discovered = result
                    .Data.Where(symbol => symbol.TradingMode == TradingMode.Spot)
                    .Where(symbol => IsValueableBitcoinPair(symbol.BaseAsset, symbol.QuoteAsset))
                    .Select(symbol => symbol.SharedSymbol ?? new SharedSymbol(TradingMode.Spot, symbol.BaseAsset, symbol.QuoteAsset))
                    .DistinctBy(SymbolKey, StringComparer.OrdinalIgnoreCase)
                    .ToList();

                if (discovered.Count > 0)
                    return (discovered, true);
            }
        }
        catch (Exception exception)
        {
            _logger.LogDebug(
                exception,
                "Reading the {Exchange} spot symbol listing failed; probing known quote assets instead.",
                _exchange.DisplayName
            );
        }

        return (BuildFallbackSymbols(), false);
    }

    private static List<SharedSymbol> BuildFallbackSymbols()
    {
        var symbols = new List<SharedSymbol>(FallbackAssets.Count * 2);
        var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

        foreach (var asset in FallbackAssets)
        {
            foreach (var (baseAsset, quoteAsset) in new[] { ("BTC", asset), (asset, "BTC") })
            {
                var key = $"{baseAsset}/{quoteAsset}";
                if (seen.Add(key))
                    symbols.Add(new SharedSymbol(TradingMode.Spot, baseAsset, quoteAsset));
            }
        }

        return symbols;
    }

    private async Task<(List<SharedUserTrade> Trades, Exception? Error)> LoadTradesAsync(
        ISpotOrderRestClient orderClient,
        SharedSymbol symbol,
        bool failOnError,
        CancellationToken cancellationToken
    )
    {
        var options = orderClient.GetSpotUserTradesOptions;
        var limit = options.MaxLimit > 0 ? options.MaxLimit : (int?)null;
        var request = new GetUserTradesRequest(symbol, limit: limit);
        var trades = new List<SharedUserTrade>();
        INextPageToken? pageToken = null;

        for (var page = 0; page < MaxPagesPerSymbol; page++)
        {
            ExchangeWebResult<SharedUserTrade[]> result;
            try
            {
                result = await orderClient.GetSpotUserTradesAsync(request, pageToken, cancellationToken);
            }
            catch (Exception exception)
            {
                return (trades, exception);
            }

            if (!result.Success)
            {
                var reason = string.IsNullOrWhiteSpace(result.Error?.Message)
                    ? result.Error?.Code is { } code ? $"error code {code}" : "unknown error"
                    : result.Error.Message;

                var error = new ApplicationException(
                    $"{_exchange.DisplayName} could not return the {symbol.BaseAsset}/{symbol.QuoteAsset} trade history: "
                        + reason
                );

                // The caller decides whether a miss is expected. When the pair list
                // had to be guessed, one error usually means the exchange does not
                // list that pair; when every probe fails it is a credential or
                // connectivity problem and the caller must surface it.
                if (!failOnError && trades.Count == 0)
                {
                    _logger.LogDebug(
                        "Probing {Base}/{Quote} on {Exchange} returned an error, which is expected for pairs the exchange does not list.",
                        symbol.BaseAsset,
                        symbol.QuoteAsset,
                        _exchange.DisplayName
                    );
                }

                return (trades, error);
            }

            if (result.Data is { Length: > 0 })
                trades.AddRange(result.Data);

            pageToken = result.NextPageToken;

            if (pageToken is null)
                break;
        }

        if (pageToken is not null)
        {
            return (
                trades,
                new ApplicationException(
                    $"{_exchange.DisplayName} returned more than {MaxPagesPerSymbol} pages of "
                        + $"{symbol.BaseAsset}/{symbol.QuoteAsset} trades and the import was stopped."
                )
            );
        }

        return (trades, null);
    }

    internal static TransactionInfo? MapTrade(
        CryptoExchangeName exchangeName,
        SharedSymbol symbol,
        SharedUserTrade trade
    )
    {
        if (trade.Side is null || trade.Quantity <= 0 || trade.Price <= 0)
            return null;

        var bitcoinIsBase = IsBitcoin(symbol.BaseAsset);
        var bitcoinIsQuote = IsBitcoin(symbol.QuoteAsset);

        if (bitcoinIsBase == bitcoinIsQuote)
            return null;

        var counterAsset = bitcoinIsBase ? symbol.QuoteAsset : symbol.BaseAsset;

        if (!TryGetFiatCurrency(counterAsset, out var fiatCurrency))
            return null;

        decimal bitcoinAmount;
        decimal fiatAmount;
        TransactionType transactionType;

        if (bitcoinIsBase)
        {
            bitcoinAmount = trade.Quantity;
            fiatAmount = trade.Quantity * trade.Price;
            transactionType = trade.Side == SharedOrderSide.Buy
                ? TransactionType.Buy
                : TransactionType.Sell;
        }
        else
        {
            // The pair is quoted in Bitcoin, so the user paid Bitcoin for the base
            // asset and received `Quantity * Price` Bitcoin.
            bitcoinAmount = trade.Quantity * trade.Price;
            fiatAmount = trade.Quantity;
            transactionType = trade.Side == SharedOrderSide.Sell
                ? TransactionType.Buy
                : TransactionType.Sell;
        }

        if (bitcoinAmount <= 0 || fiatAmount <= 0)
            return null;

        var marketPrice = fiatAmount / bitcoinAmount;

        return new TransactionInfo(
            new TransactionId(Guid.NewGuid()),
            transactionType,
            new FiatAmount(fiatAmount, fiatCurrency),
            new BitcoinAmount(bitcoinAmount),
            new FiatAmount(marketPrice, fiatCurrency),
            ToUtc(trade.Timestamp),
            TransactionSource.FromExchange(exchangeName)
        );
    }

    internal static bool IsValueableBitcoinPair(string baseAsset, string quoteAsset)
    {
        var bitcoinIsBase = IsBitcoin(baseAsset);
        var bitcoinIsQuote = IsBitcoin(quoteAsset);

        if (bitcoinIsBase == bitcoinIsQuote)
            return false;

        return TryGetFiatCurrency(bitcoinIsBase ? quoteAsset : baseAsset, out _);
    }

    internal static bool TryGetFiatCurrency(string asset, out FiatCurrency fiatCurrency)
    {
        var ticker = asset.Trim().ToUpperInvariant();

        if (StablecoinPegs.TryGetValue(ticker, out var pegged))
        {
            fiatCurrency = pegged;
            return true;
        }

        try
        {
            fiatCurrency = FiatCurrency.GetByTicker(ticker);
            return true;
        }
        catch (ArgumentOutOfRangeException)
        {
            fiatCurrency = FiatCurrency.UsDollar;
            return false;
        }
    }

    private static bool IsBitcoin(string asset) =>
        string.Equals(asset, "BTC", StringComparison.OrdinalIgnoreCase)
        || string.Equals(asset, "XBT", StringComparison.OrdinalIgnoreCase);

    private static string SymbolKey(SharedSymbol symbol) => $"{symbol.BaseAsset}/{symbol.QuoteAsset}";

    private static string BuildTradeKey(SharedSymbol symbol, SharedUserTrade trade)
    {
        var identifier = string.IsNullOrWhiteSpace(trade.Id)
            ? $"{trade.Timestamp.Ticks}:{trade.Quantity}:{trade.Price}:{trade.Side}"
            : trade.Id;

        return $"{SymbolKey(symbol)}:{identifier}";
    }

    private static DateTimeOffset ToUtc(DateTime timestamp) =>
        new(
            timestamp.Kind == DateTimeKind.Unspecified
                ? DateTime.SpecifyKind(timestamp, DateTimeKind.Utc)
                : timestamp.ToUniversalTime()
        );
}
