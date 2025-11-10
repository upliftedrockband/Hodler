using System.Text;
using System.Text.Json;
using CryptoExchange.Net.Authentication;
using GateIo.Net.Enums;
using GateIo.Net.Interfaces.Clients;
using Hodler.Domain.BitcoinPrices.Failures;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.GateIo;

public class GateIoApiClient : ICryptoExchangeApiClient
{
    private readonly IDistributedCache _cache;
    private readonly IGateIoRestClient _gateIoRestClient;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public GateIoApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService,
        IGateIoRestClient gateIoRestClient
    )
    {
        _cache = cache;
        _userSettingsQueryService = userSettingsQueryService;
        _gateIoRestClient = gateIoRestClient;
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

        await InitGateIoApiCredentialsAsync(userId, cancellationToken);
        var transactions = await LoadGateIoTransactionsAsync(cancellationToken);

        await CacheTransactionsAsync(transactions, userId, cancellationToken);

        return transactions;
    }

    private async Task InitGateIoApiCredentialsAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, ApiKeyName.GateIo, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure("Gate.io"));

        var apiCredentials = new ApiCredentials(apiKey.Value, apiKey.Secret!);
        _gateIoRestClient.SetApiCredentials(apiCredentials);
    }

    private async Task<List<TransactionInfo>> LoadGateIoTransactionsAsync(CancellationToken cancellationToken)
    {
        var transactions = new List<TransactionInfo>();
        var btcPairs = new[] { "BTC_USDT", "BTC_USD", "BTC_EUR" };

        foreach (var pair in btcPairs)
        {
            var tradesResult = await _gateIoRestClient.SpotApi.Trading.GetUserTradesAsync(
                pair,
                ct: cancellationToken
            );

            if (!tradesResult.Success)
                continue;

            foreach (var trade in tradesResult.Data)
            {
                var isBuy = trade.Side == OrderSide.Buy;
                var bitcoinAmount = new BitcoinAmount(trade.Quantity);
                var fiatCurrency = GetFiatCurrency(pair);
                var fiatAmount = new FiatAmount(trade.QuoteQuantity, fiatCurrency);
                var marketPrice = new FiatAmount(trade.Price, fiatCurrency);

                transactions.Add(new TransactionInfo(
                    new TransactionId(Guid.NewGuid()),
                    isBuy ? TransactionType.Buy : TransactionType.Sell,
                    fiatAmount,
                    bitcoinAmount,
                    marketPrice,
                    trade.CreateTime,
                    TransactionSource.FromExchange(CryptoExchangeName.GateIo)
                ));
            }
        }

        return transactions;
    }

    private static FiatCurrency GetFiatCurrency(string pair)
    {
        if (pair.EndsWith("_USDT") || pair.EndsWith("_USD"))
            return FiatCurrency.UsDollar;
        if (pair.EndsWith("_EUR"))
            return FiatCurrency.Euro;
        return FiatCurrency.UsDollar;
    }

    private static string CacheKey(UserId userId) => $"{userId}-Trades-GateIo";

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
