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
using Microsoft.Extensions.Caching.Distributed;
using WhiteBit.Net.Enums;
using WhiteBit.Net.Interfaces.Clients;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.WhiteBit;

public class WhiteBitApiClient : ICryptoExchangeApiClient
{
    private readonly IDistributedCache _cache;
    private readonly IWhiteBitRestClient _whiteBitRestClient;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public WhiteBitApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService,
        IWhiteBitRestClient whiteBitRestClient
    )
    {
        _cache = cache;
        _userSettingsQueryService = userSettingsQueryService;
        _whiteBitRestClient = whiteBitRestClient;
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

        await InitWhiteBitApiCredentialsAsync(userId, cancellationToken);
        var transactions = await LoadWhiteBitTransactionsAsync(cancellationToken);

        await CacheTransactionsAsync(transactions, userId, cancellationToken);

        return transactions;
    }

    private async Task InitWhiteBitApiCredentialsAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, ApiKeyName.WhiteBit, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure("WhiteBit"));

        var apiCredentials = new ApiCredentials(apiKey.Value, apiKey.Secret!);
        _whiteBitRestClient.SetApiCredentials(apiCredentials);
    }

    private async Task<List<TransactionInfo>> LoadWhiteBitTransactionsAsync(CancellationToken cancellationToken)
    {
        var transactions = new List<TransactionInfo>();
        var btcMarkets = new[] { "BTC_USDT", "BTC_USD", "BTC_EUR" };

        foreach (var market in btcMarkets)
        {
            var tradesResult = await _whiteBitRestClient.V4Api.Trading.GetUserTradesAsync(
                market: market,
                ct: cancellationToken
            );

            if (!tradesResult.Success)
                continue;

            foreach (var trade in tradesResult.Data.Records)
            {
                var isBuy = trade.Side == OrderSide.Buy;
                var bitcoinAmount = new BitcoinAmount(trade.Quantity);
                var fiatCurrency = GetFiatCurrency(market);
                var fiatAmount = new FiatAmount(trade.QuoteQuantity, fiatCurrency);
                var marketPrice = new FiatAmount(trade.Price, fiatCurrency);

                transactions.Add(new TransactionInfo(
                    new TransactionId(Guid.NewGuid()),
                    isBuy ? TransactionType.Buy : TransactionType.Sell,
                    fiatAmount,
                    bitcoinAmount,
                    marketPrice,
                    trade.Time,
                    TransactionSource.FromExchange(CryptoExchangeName.WhiteBit)
                ));
            }
        }

        return transactions;
    }

    private static FiatCurrency GetFiatCurrency(string market)
    {
        if (market.EndsWith("_USDT") || market.EndsWith("_USD"))
            return FiatCurrency.UsDollar;
        if (market.EndsWith("_EUR"))
            return FiatCurrency.Euro;
        return FiatCurrency.UsDollar;
    }

    private static string CacheKey(UserId userId) => $"{userId}-Trades-WhiteBit";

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
