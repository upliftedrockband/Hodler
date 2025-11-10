using System.Text;
using System.Text.Json;
using BitMart.Net.Enums;
using BitMart.Net.Interfaces.Clients;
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

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.BitMart;

public class BitMartApiClient : ICryptoExchangeApiClient
{
    private readonly IDistributedCache _cache;
    private readonly IBitMartRestClient _bitMartRestClient;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public BitMartApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService,
        IBitMartRestClient bitMartRestClient
    )
    {
        _cache = cache;
        _userSettingsQueryService = userSettingsQueryService;
        _bitMartRestClient = bitMartRestClient;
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

        await InitBitMartApiCredentialsAsync(userId, cancellationToken);
        var transactions = await LoadBitMartTransactionsAsync(cancellationToken);

        await CacheTransactionsAsync(transactions, userId, cancellationToken);

        return transactions;
    }

    private async Task InitBitMartApiCredentialsAsync(UserId userId, CancellationToken cancellationToken)
    {
        var apiKey = await _userSettingsQueryService.GetApiKeyAsync(userId, ApiKeyName.BitMart, cancellationToken);

        if (apiKey is null)
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure("BitMart"));

        var apiCredentials = new ApiCredentials(apiKey.Value, apiKey.Secret!);
        _bitMartRestClient.SetApiCredentials(apiCredentials);
    }

    private async Task<List<TransactionInfo>> LoadBitMartTransactionsAsync(CancellationToken cancellationToken)
    {
        var transactions = new List<TransactionInfo>();
        var btcSymbols = new[] { "BTC_USDT", "BTC_USD", "BTC_EUR" };

        foreach (var symbol in btcSymbols)
        {
            var tradesResult = await _bitMartRestClient.SpotApi.Trading.GetUserTradesAsync(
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
                    TransactionSource.FromExchange(CryptoExchangeName.BitMart)
                ));
            }
        }

        return transactions;
    }

    private static FiatCurrency GetFiatCurrency(string symbol)
    {
        if (symbol.EndsWith("_USDT") || symbol.EndsWith("_USD"))
            return FiatCurrency.UsDollar;
        if (symbol.EndsWith("_EUR"))
            return FiatCurrency.Euro;
        return FiatCurrency.UsDollar;
    }

    private static string CacheKey(UserId userId) => $"{userId}-Trades-BitMart";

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
