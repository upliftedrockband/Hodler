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
using OKX.Net.Enums;
using OKX.Net.Interfaces.Clients;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.OKX;

public class OKXApiClient : ICryptoExchangeApiClient
{
    private readonly IDistributedCache _cache;
    private readonly IOKXRestClient _okxRestClient;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public OKXApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService,
        IOKXRestClient okxRestClient
    )
    {
        _cache = cache;
        _userSettingsQueryService = userSettingsQueryService;
        _okxRestClient = okxRestClient;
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

        await InitOKXApiCredentialsAsync(userId, cancellationToken);
        var transactions = await LoadOKXTransactionsAsync(cancellationToken);

        await CacheTransactionsAsync(transactions, userId, cancellationToken);

        return transactions;
    }

    private async Task InitOKXApiCredentialsAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, ApiKeyName.OKX, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure("OKX"));

        var apiCredentials = new ApiCredentials(apiKey.Value, apiKey.Secret!);
        _okxRestClient.SetApiCredentials(apiCredentials);
    }

    private async Task<List<TransactionInfo>> LoadOKXTransactionsAsync(CancellationToken cancellationToken)
    {
        var transactions = new List<TransactionInfo>();
        var btcInstruments = new[] { "BTC-USDT", "BTC-USD", "BTC-EUR" };

        foreach (var instrument in btcInstruments)
        {
            var tradesResult = await _okxRestClient.UnifiedApi.Trading.GetUserTradesAsync(
                InstrumentType.Spot,
                instrumentId: instrument,
                ct: cancellationToken
            );

            if (!tradesResult.Success)
                continue;

            foreach (var trade in tradesResult.Data)
            {
                var isBuy = trade.Side == OKX.Net.Enums.OrderSide.Buy;
                var bitcoinAmount = new BitcoinAmount(trade.Quantity);
                var fiatCurrency = GetFiatCurrency(instrument);
                var fiatAmount = new FiatAmount(trade.Quantity * trade.Price, fiatCurrency);
                var marketPrice = new FiatAmount(trade.Price, fiatCurrency);

                transactions.Add(new TransactionInfo(
                    new TransactionId(Guid.NewGuid()),
                    isBuy ? TransactionType.Buy : TransactionType.Sell,
                    fiatAmount,
                    bitcoinAmount,
                    marketPrice,
                    trade.Timestamp,
                    TransactionSource.FromExchange(CryptoExchangeName.OKX)
                ));
            }
        }

        return transactions;
    }

    private static FiatCurrency GetFiatCurrency(string instrument)
    {
        if (instrument.EndsWith("-USDT") || instrument.EndsWith("-USD"))
            return FiatCurrency.UsDollar;
        if (instrument.EndsWith("-EUR"))
            return FiatCurrency.Euro;
        return FiatCurrency.UsDollar;
    }

    private static string CacheKey(UserId userId) => $"{userId}-Trades-OKX";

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
