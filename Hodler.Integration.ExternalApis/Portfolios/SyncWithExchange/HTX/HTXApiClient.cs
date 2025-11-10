using System.Text;
using System.Text.Json;
using CryptoExchange.Net.Authentication;
using Hodler.Domain.BitcoinPrices.Failures;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using HTX.Net.Enums;
using HTX.Net.Interfaces.Clients;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.HTX;

public class HTXApiClient : ICryptoExchangeApiClient
{
    private readonly IDistributedCache _cache;
    private readonly IHTXRestClient _htxRestClient;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public HTXApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService,
        IHTXRestClient htxRestClient
    )
    {
        _cache = cache;
        _userSettingsQueryService = userSettingsQueryService;
        _htxRestClient = htxRestClient;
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

        await InitHTXApiCredentialsAsync(userId, cancellationToken);
        var transactions = await LoadHTXTransactionsAsync(cancellationToken);

        await CacheTransactionsAsync(transactions, userId, cancellationToken);

        return transactions;
    }

    private async Task InitHTXApiCredentialsAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, ApiKeyName.HTX, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure("HTX"));

        var apiCredentials = new ApiCredentials(apiKey.Value, apiKey.Secret!);
        _htxRestClient.SetApiCredentials(apiCredentials);
    }

    private async Task<List<TransactionInfo>> LoadHTXTransactionsAsync(CancellationToken cancellationToken)
    {
        var transactions = new List<TransactionInfo>();
        var btcSymbols = new[] { "btcusdt", "btcusd", "btceur" };

        foreach (var symbol in btcSymbols)
        {
            var tradesResult = await _htxRestClient.SpotApi.Trading.GetUserTradesAsync(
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
                    trade.Timestamp,
                    TransactionSource.FromExchange(CryptoExchangeName.HTX)
                ));
            }
        }

        return transactions;
    }

    private static FiatCurrency GetFiatCurrency(string symbol)
    {
        if (symbol.EndsWith("usdt") || symbol.EndsWith("usd"))
            return FiatCurrency.UsDollar;
        if (symbol.EndsWith("eur"))
            return FiatCurrency.Euro;
        return FiatCurrency.UsDollar;
    }

    private static string CacheKey(UserId userId) => $"{userId}-Trades-HTX";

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
