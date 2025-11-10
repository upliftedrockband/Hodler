using System.Text;
using System.Text.Json;
using CryptoCom.Net.Enums;
using CryptoCom.Net.Interfaces.Clients;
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

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.CryptoCom;

public class CryptoComApiClient : ICryptoExchangeApiClient
{
    private readonly IDistributedCache _cache;
    private readonly ICryptoComRestClient _cryptoComRestClient;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public CryptoComApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService,
        ICryptoComRestClient cryptoComRestClient
    )
    {
        _cache = cache;
        _userSettingsQueryService = userSettingsQueryService;
        _cryptoComRestClient = cryptoComRestClient;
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

        await InitCryptoComApiCredentialsAsync(userId, cancellationToken);
        var transactions = await LoadCryptoComTransactionsAsync(cancellationToken);

        await CacheTransactionsAsync(transactions, userId, cancellationToken);

        return transactions;
    }

    private async Task InitCryptoComApiCredentialsAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, ApiKeyName.CryptoCom, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure("Crypto.com"));

        var apiCredentials = new ApiCredentials(apiKey.Value, apiKey.Secret!);
        _cryptoComRestClient.SetApiCredentials(apiCredentials);
    }

    private async Task<List<TransactionInfo>> LoadCryptoComTransactionsAsync(CancellationToken cancellationToken)
    {
        var transactions = new List<TransactionInfo>();
        var btcInstruments = new[] { "BTC_USDT", "BTC_USD", "BTC_EUR" };

        foreach (var instrument in btcInstruments)
        {
            var tradesResult = await _cryptoComRestClient.ExchangeApi.Trading.GetUserTradesAsync(
                instrumentName: instrument,
                ct: cancellationToken
            );

            if (!tradesResult.Success)
                continue;

            foreach (var trade in tradesResult.Data)
            {
                var isBuy = trade.Side == OrderSide.Buy;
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
                    trade.CreateTime,
                    TransactionSource.FromExchange(CryptoExchangeName.CryptoCom)
                ));
            }
        }

        return transactions;
    }

    private static FiatCurrency GetFiatCurrency(string instrument)
    {
        if (instrument.EndsWith("_USDT") || instrument.EndsWith("_USD"))
            return FiatCurrency.UsDollar;
        if (instrument.EndsWith("_EUR"))
            return FiatCurrency.Euro;
        return FiatCurrency.UsDollar;
    }

    private static string CacheKey(UserId userId) => $"{userId}-Trades-CryptoCom";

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
