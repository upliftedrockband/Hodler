using System.Collections.Concurrent;
using System.Text;
using System.Text.Json;
using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;

/// <summary>
/// Abstract base class for CCXT-based exchange API clients.
/// Provides common functionality for caching, authentication, and transaction mapping.
/// </summary>
public abstract class CcxtExchangeApiClientBase : ICryptoExchangeApiClient
{
    private readonly IDistributedCache _cache;
    private readonly IUserSettingsQueryService _userSettingsQueryService;
    private readonly CryptoExchangeName _exchangeName;
    private readonly ApiKeyName _apiKeyName;

    // Static dictionary for currency mapping with better performance
    protected static readonly ConcurrentDictionary<string, FiatCurrency> CurrencyMappings = new(
        StringComparer.OrdinalIgnoreCase)
    {
        ["USD"] = FiatCurrency.UsDollar,
        ["USDT"] = FiatCurrency.UsDollar,
        ["USDC"] = FiatCurrency.UsDollar,
        ["BUSD"] = FiatCurrency.UsDollar,
        ["EUR"] = FiatCurrency.Euro,
        ["GBP"] = FiatCurrency.BritishPound,
        ["CHF"] = FiatCurrency.SwissFranc,
        ["TRY"] = FiatCurrency.TurkishLira,
        ["PLN"] = FiatCurrency.PolishZloty,
        ["HUF"] = FiatCurrency.HungarianForint,
        ["CZK"] = FiatCurrency.CzechKoruna,
        ["SEK"] = FiatCurrency.SwedishKrona,
        ["DKK"] = FiatCurrency.DanishKrone
    };

    protected CcxtExchangeApiClientBase(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService,
        CryptoExchangeName exchangeName,
        ApiKeyName apiKeyName)
    {
        _cache = cache;
        _userSettingsQueryService = userSettingsQueryService;
        _exchangeName = exchangeName;
        _apiKeyName = apiKeyName;
    }

    /// <summary>
    /// Gets the CCXT exchange instance configured with user credentials.
    /// </summary>
    protected abstract Exchange CreateExchangeInstance();

    /// <summary>
    /// Gets the list of Bitcoin trading pairs to query for this exchange.
    /// Override to customize per exchange.
    /// </summary>
    protected virtual string[] GetBitcoinTradingPairs()
    {
        return new[]
        {
            "BTC/USDT", "BTC/USD", "BTC/USDC", "BTC/BUSD",
            "BTC/EUR", "BTC/GBP", "BTC/CHF"
        };
    }

    public async Task<IReadOnlyCollection<TransactionInfo>> GetTransactionsAsync(
        UserId userId,
        CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(userId);

        var cachedTransactions = await _cache.GetAsync(CacheKey(userId), cancellationToken);

        if (cachedTransactions is not null)
        {
            var transactionsFromCache = JsonSerializer.Deserialize<List<TransactionInfo>>(cachedTransactions);
            return transactionsFromCache ?? new List<TransactionInfo>();
        }

        var exchange = await InitializeExchangeAsync(userId, cancellationToken);
        var transactions = await LoadTransactionsFromExchangeAsync(exchange, cancellationToken);

        await CacheTransactionsAsync(transactions, userId, cancellationToken);

        return transactions;
    }

    private async Task<Exchange> InitializeExchangeAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, _apiKeyName, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(
                new Domain.BitcoinPrices.Failures.NoApiKeyProvidedFailure(_exchangeName.ToString()));

        var exchange = CreateExchangeInstance();
        exchange.apiKey = apiKey.Value;
        exchange.secret = apiKey.Secret;

        return exchange;
    }

    private async Task<List<TransactionInfo>> LoadTransactionsFromExchangeAsync(
        Exchange exchange,
        CancellationToken cancellationToken)
    {
        var transactions = new List<TransactionInfo>();
        var tradingPairs = GetBitcoinTradingPairs();

        foreach (var symbol in tradingPairs)
        {
            try
            {
                // Fetch trades for this symbol
                var tradesResult = await exchange.fetchMyTrades(symbol);

                if (tradesResult == null)
                    continue;

                // CCXT returns a List<object>
                var tradesList = tradesResult as System.Collections.IEnumerable;
                if (tradesList == null)
                    continue;

                foreach (var tradeObj in tradesList)
                {
                    if (tradeObj is Dictionary<string, object> trade)
                    {
                        var transactionInfo = MapTradeToTransactionInfo(trade, symbol);
                        if (transactionInfo != null)
                        {
                            transactions.Add(transactionInfo);
                        }
                    }
                }
            }
            catch
            {
                // Skip pairs that are not supported by this exchange
                continue;
            }
        }

        return transactions;
    }

    protected virtual TransactionInfo? MapTradeToTransactionInfo(Dictionary<string, object> trade, string symbol)
    {
        try
        {
            // Extract trade data from CCXT format
            var timestamp = trade.ContainsKey("timestamp") && trade["timestamp"] != null
                ? DateTimeOffset.FromUnixTimeMilliseconds(Convert.ToInt64(trade["timestamp"]))
                : DateTimeOffset.UtcNow;

            var side = trade.ContainsKey("side") ? trade["side"]?.ToString() : null;
            var isBuy = side?.Equals("buy", StringComparison.OrdinalIgnoreCase) ?? false;

            var amount = trade.ContainsKey("amount") ? Convert.ToDecimal(trade["amount"]) : 0m;
            var price = trade.ContainsKey("price") ? Convert.ToDecimal(trade["price"]) : 0m;
            var cost = trade.ContainsKey("cost") ? Convert.ToDecimal(trade["cost"]) : amount * price;

            // Extract fee if available
            BitcoinAmount? transactionFee = null;
            if (trade.ContainsKey("fee") && trade["fee"] is Dictionary<string, object> feeDict)
            {
                if (feeDict.ContainsKey("cost") && feeDict.ContainsKey("currency"))
                {
                    var feeCurrency = feeDict["currency"]?.ToString();
                    if (feeCurrency?.Equals("BTC", StringComparison.OrdinalIgnoreCase) ?? false)
                    {
                        var feeCost = Convert.ToDecimal(feeDict["cost"]);
                        transactionFee = new BitcoinAmount(feeCost);
                    }
                }
            }

            // Determine fiat currency from symbol (e.g., "BTC/USDT" -> USDT)
            var quoteCurrency = symbol.Split('/').LastOrDefault() ?? "USD";
            var fiatCurrency = GetFiatCurrency(quoteCurrency);

            return new TransactionInfo(
                new TransactionId(Guid.NewGuid()),
                isBuy ? TransactionType.Buy : TransactionType.Sell,
                new FiatAmount(cost, fiatCurrency),
                new BitcoinAmount(amount),
                new FiatAmount(price, fiatCurrency),
                timestamp,
                TransactionSource.FromExchange(_exchangeName),
                transactionFee
            );
        }
        catch
        {
            // Skip malformed trades
            return null;
        }
    }

    protected static FiatCurrency GetFiatCurrency(string currencyCode)
    {
        return CurrencyMappings.GetValueOrDefault(currencyCode, FiatCurrency.UsDollar);
    }

    private string CacheKey(UserId userId) => $"{userId}-Trades-{_exchangeName}";

    private async Task CacheTransactionsAsync(
        List<TransactionInfo> transactions,
        UserId userId,
        CancellationToken cancellationToken)
    {
        var cachingLifeDuration = TimeSpan.FromMinutes(60);
        var cacheOptions = new DistributedCacheEntryOptions { SlidingExpiration = cachingLifeDuration };
        var transactionBytes = Encoding.UTF8.GetBytes(JsonSerializer.Serialize(transactions));

        await _cache.SetAsync(CacheKey(userId), transactionBytes, cacheOptions, cancellationToken);
    }
}
