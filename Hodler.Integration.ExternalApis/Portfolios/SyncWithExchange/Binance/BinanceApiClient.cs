using System.Text;
using System.Text.Json;
using Binance.Net.Interfaces.Clients;
using CryptoExchange.Net.Authentication;
using Hodler.Domain.BitcoinPrices.Failures;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.Caching.Distributed;
using TransactionType = Hodler.Domain.Portfolios.Models.Transactions.TransactionType;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Binance;

public class BinanceApiClient : ICryptoExchangeApiClient
{
    private readonly IBinanceRestClient _binanceRestClient;
    private readonly IDistributedCache _cache;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public BinanceApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService,
        IBinanceRestClient binanceRestClient
    )
    {
        _cache = cache;
        _userSettingsQueryService = userSettingsQueryService;
        _binanceRestClient = binanceRestClient;
    }

    public async Task<IReadOnlyCollection<TransactionInfo>> GetTransactionsAsync(
        UserId userId,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        var cachedTransactions = await _cache.GetAsync(CacheKey(userId), cancellationToken);

        if (cachedTransactions is not null)
        {
            var transactionsFromCache = JsonSerializer.Deserialize<List<TransactionInfo>>(cachedTransactions);
            return transactionsFromCache ?? new List<TransactionInfo>();
        }

        await InitBinanceApiCredentialsAsync(userId, cancellationToken);
        var transactions = await LoadBinanceTransactionsAsync(cancellationToken);

        await CacheTransactionsAsync(transactions, userId, cancellationToken);

        return transactions;
    }

    private async Task InitBinanceApiCredentialsAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, ApiKeyName.Binance, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure("Binance"));

        var apiCredentials = new ApiCredentials(apiKey.Value, apiKey.Secret!);
        _binanceRestClient.SetApiCredentials(apiCredentials);
    }

    private async Task<List<TransactionInfo>> LoadBinanceTransactionsAsync(CancellationToken cancellationToken)
    {
        var transactions = new List<TransactionInfo>();
        var btcPairs = new[] { "BTCUSDT", "BTCBUSD", "BTCEUR", "BTCGBP" };

        foreach (var symbol in btcPairs)
        {
            var tradesResult = await _binanceRestClient.SpotApi.Trading.GetUserTradesAsync(
                symbol: symbol,
                ct: cancellationToken
            );

            if (!tradesResult.Success)
                continue; // Skip this pair if it fails

            foreach (var trade in tradesResult.Data)
            {
                var isBuy = trade.IsBuyer;
                var bitcoinAmount = new BitcoinAmount(trade.Quantity);
                var fiatAmount = new FiatAmount(trade.QuoteQuantity, GetFiatCurrency(symbol));
                var marketPrice = new FiatAmount(trade.Price, GetFiatCurrency(symbol));

                transactions.Add(new TransactionInfo(
                    new TransactionId(Guid.NewGuid()),
                    isBuy ? TransactionType.Buy : TransactionType.Sell,
                    fiatAmount,
                    bitcoinAmount,
                    marketPrice,
                    trade.Timestamp,
                    TransactionSource.FromExchange(CryptoExchangeName.Binance)
                ));
            }
        }

        return transactions;
    }

    private static FiatCurrency GetFiatCurrency(string symbol)
    {
        if (symbol.EndsWith("USDT") || symbol.EndsWith("BUSD"))
            return FiatCurrency.UsDollar;
        if (symbol.EndsWith("EUR"))
            return FiatCurrency.Euro;
        if (symbol.EndsWith("GBP"))
            return FiatCurrency.BritishPound;

        return FiatCurrency.UsDollar;
    }

    private static string CacheKey(UserId userId) => $"{userId}-Trades-Binance";

    private async Task CacheTransactionsAsync(
        List<TransactionInfo> transactions,
        UserId userId,
        CancellationToken cancellationToken
    )
    {
        var cachingLifeDuration = TimeSpan.FromMinutes(60);
        var cacheOptions = new DistributedCacheEntryOptions { SlidingExpiration = cachingLifeDuration };
        var transactionBytes = Encoding.UTF8.GetBytes(JsonSerializer.Serialize(transactions));

        await _cache.SetAsync(CacheKey(userId), transactionBytes, cacheOptions, cancellationToken);
    }
}