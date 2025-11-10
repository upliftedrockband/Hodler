using System.Text;
using System.Text.Json;
using CoinEx.Net.Enums;
using CoinEx.Net.Interfaces.Clients;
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

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.CoinEx;

public class CoinExApiClient : ICryptoExchangeApiClient
{
    private readonly IDistributedCache _cache;
    private readonly ICoinExRestClient _coinExRestClient;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public CoinExApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService,
        ICoinExRestClient coinExRestClient
    )
    {
        _cache = cache;
        _userSettingsQueryService = userSettingsQueryService;
        _coinExRestClient = coinExRestClient;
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

        await InitCoinExApiCredentialsAsync(userId, cancellationToken);
        var transactions = await LoadCoinExTransactionsAsync(cancellationToken);

        await CacheTransactionsAsync(transactions, userId, cancellationToken);

        return transactions;
    }

    private async Task InitCoinExApiCredentialsAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, ApiKeyName.CoinEx, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure("CoinEx"));

        var apiCredentials = new ApiCredentials(apiKey.Value, apiKey.Secret!);
        _coinExRestClient.SetApiCredentials(apiCredentials);
    }

    private async Task<List<TransactionInfo>> LoadCoinExTransactionsAsync(CancellationToken cancellationToken)
    {
        var transactions = new List<TransactionInfo>();
        var btcSymbols = new[] { "BTCUSDT", "BTCUSD", "BTCEUR" };

        foreach (var symbol in btcSymbols)
        {
            var tradesResult = await _coinExRestClient.SpotApiV2.Trading.GetUserTradesAsync(
                symbol: symbol,
                ct: cancellationToken
            );

            if (!tradesResult.Success)
                continue;

            foreach (var trade in tradesResult.Data)
            {
                var isBuy = trade.Side == OrderSide.Buy;
                var bitcoinAmount = new BitcoinAmount(trade.Quantity);
                var fiatCurrency = GetFiatCurrency(symbol);
                var fiatAmount = new FiatAmount(trade.QuoteQuantity, fiatCurrency);
                var marketPrice = new FiatAmount(trade.Price, fiatCurrency);

                transactions.Add(new TransactionInfo(
                    new TransactionId(Guid.NewGuid()),
                    isBuy ? TransactionType.Buy : TransactionType.Sell,
                    fiatAmount,
                    bitcoinAmount,
                    marketPrice,
                    trade.CreateTime,
                    TransactionSource.FromExchange(CryptoExchangeName.CoinEx)
                ));
            }
        }

        return transactions;
    }

    private static FiatCurrency GetFiatCurrency(string symbol)
    {
        if (symbol.EndsWith("USDT") || symbol.EndsWith("USD"))
            return FiatCurrency.UsDollar;
        if (symbol.EndsWith("EUR"))
            return FiatCurrency.Euro;
        return FiatCurrency.UsDollar;
    }

    private static string CacheKey(UserId userId) => $"{userId}-Trades-CoinEx";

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
