using System.Text;
using System.Text.Json;
using Bitfinex.Net.Enums;
using Bitfinex.Net.Interfaces.Clients;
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

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Bitfinex;

public class BitfinexApiClient : ICryptoExchangeApiClient
{
    private readonly IDistributedCache _cache;
    private readonly IBitfinexRestClient _bitfinexRestClient;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public BitfinexApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService,
        IBitfinexRestClient bitfinexRestClient
    )
    {
        _cache = cache;
        _userSettingsQueryService = userSettingsQueryService;
        _bitfinexRestClient = bitfinexRestClient;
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

        await InitBitfinexApiCredentialsAsync(userId, cancellationToken);
        var transactions = await LoadBitfinexTransactionsAsync(cancellationToken);

        await CacheTransactionsAsync(transactions, userId, cancellationToken);

        return transactions;
    }

    private async Task InitBitfinexApiCredentialsAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, ApiKeyName.Bitfinex, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure("Bitfinex"));

        var apiCredentials = new ApiCredentials(apiKey.Value, apiKey.Secret!);
        _bitfinexRestClient.SetApiCredentials(apiCredentials);
    }

    private async Task<List<TransactionInfo>> LoadBitfinexTransactionsAsync(CancellationToken cancellationToken)
    {
        var transactions = new List<TransactionInfo>();
        var btcSymbols = new[] { "tBTCUSD", "tBTCUST", "tBTCEUR" };

        foreach (var symbol in btcSymbols)
        {
            var tradesResult = await _bitfinexRestClient.SpotApi.Trading.GetUserTradesAsync(
                symbol: symbol,
                ct: cancellationToken
            );

            if (!tradesResult.Success)
                continue;

            foreach (var trade in tradesResult.Data)
            {
                var isBuy = trade.Quantity > 0;
                var bitcoinAmount = new BitcoinAmount(Math.Abs(trade.Quantity));
                var fiatCurrency = GetFiatCurrency(symbol);
                var fiatAmount = new FiatAmount(Math.Abs(trade.Quantity) * trade.Price, fiatCurrency);
                var marketPrice = new FiatAmount(trade.Price, fiatCurrency);

                transactions.Add(new TransactionInfo(
                    new TransactionId(Guid.NewGuid()),
                    isBuy ? TransactionType.Buy : TransactionType.Sell,
                    fiatAmount,
                    bitcoinAmount,
                    marketPrice,
                    trade.Timestamp,
                    TransactionSource.FromExchange(CryptoExchangeName.Bitfinex)
                ));
            }
        }

        return transactions;
    }

    private static FiatCurrency GetFiatCurrency(string symbol)
    {
        if (symbol.EndsWith("USD") || symbol.EndsWith("UST"))
            return FiatCurrency.UsDollar;
        if (symbol.EndsWith("EUR"))
            return FiatCurrency.Euro;
        return FiatCurrency.UsDollar;
    }

    private static string CacheKey(UserId userId) => $"{userId}-Trades-Bitfinex";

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
