using System.Text;
using System.Text.Json;
using Coinbase.Net.Interfaces.Clients;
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

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Coinbase;

public class CoinbaseApiClient : ICryptoExchangeApiClient
{
    private readonly IDistributedCache _cache;
    private readonly ICoinbaseRestClient _coinbaseRestClient;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public CoinbaseApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService,
        ICoinbaseRestClient coinbaseRestClient
    )
    {
        _cache = cache;
        _userSettingsQueryService = userSettingsQueryService;
        _coinbaseRestClient = coinbaseRestClient;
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

        await InitCoinbaseApiCredentialsAsync(userId, cancellationToken);
        var transactions = await LoadCoinbaseTransactionsAsync(cancellationToken);

        await CacheTransactionsAsync(transactions, userId, cancellationToken);

        return transactions;
    }

    private async Task InitCoinbaseApiCredentialsAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, ApiKeyName.Coinbase, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure("Coinbase"));

        var apiCredentials = new ApiCredentials(apiKey.Value, apiKey.Secret!);
        _coinbaseRestClient.SetApiCredentials(apiCredentials);
    }

    private async Task<List<TransactionInfo>> LoadCoinbaseTransactionsAsync(CancellationToken cancellationToken)
    {
        var transactions = new List<TransactionInfo>();
        
        var fillsResult = await _coinbaseRestClient.AdvancedTradeApi.Trading.GetFillsAsync(ct: cancellationToken);

        if (!fillsResult.Success)
            return transactions;

        foreach (var fill in fillsResult.Data.Where(f => f.ProductId.StartsWith("BTC-")))
        {
            var isBuy = fill.Side == Coinbase.Net.Enums.OrderSide.Buy;
            var bitcoinAmount = new BitcoinAmount(fill.Size);
            var fiatCurrency = GetFiatCurrency(fill.ProductId);
            var fiatAmount = new FiatAmount(fill.Size * fill.Price, fiatCurrency);
            var marketPrice = new FiatAmount(fill.Price, fiatCurrency);

            transactions.Add(new TransactionInfo(
                new TransactionId(Guid.NewGuid()),
                isBuy ? TransactionType.Buy : TransactionType.Sell,
                fiatAmount,
                bitcoinAmount,
                marketPrice,
                fill.TradeTime,
                TransactionSource.FromExchange(CryptoExchangeName.Coinbase)
            ));
        }

        return transactions;
    }

    private static FiatCurrency GetFiatCurrency(string productId)
    {
        if (productId.EndsWith("-USD") || productId.EndsWith("-USDT"))
            return FiatCurrency.UsDollar;
        if (productId.EndsWith("-EUR"))
            return FiatCurrency.Euro;
        if (productId.EndsWith("-GBP"))
            return FiatCurrency.BritishPound;
        return FiatCurrency.UsDollar;
    }

    private static string CacheKey(UserId userId) => $"{userId}-Trades-Coinbase";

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
