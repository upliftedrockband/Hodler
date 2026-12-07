using Bitpanda.RestClient;
using Corz.Extensions.Enumeration;
using Hodler.Domain.BitcoinPrices.Failures;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Mapster;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.BitPanda;

public class BitPandaSpotApiClient : IBitPandaSpotApiClient
{
    internal const string ApiKeyHeaderName = "X-API-KEY";
    internal const string HttpClientName = "bitpanda";

    private readonly IHttpClientFactory _httpClientFactory;
    private readonly IUserSettingsQueryService _userSettingsQueryService;

    public BitPandaSpotApiClient(
        IHttpClientFactory httpClientFactory,
        IUserSettingsQueryService userSettingsQueryService
    )
    {
        _httpClientFactory = httpClientFactory;
        _userSettingsQueryService = userSettingsQueryService;
    }

    public async Task<IReadOnlyCollection<TransactionInfo>> GetTransactionsAsync(
        UserId userId,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        var trades = await GetTradesAsync(userId, cancellationToken);
        var transactions = trades
            .Select(x => x.Adapt<TradeAttributes, TransactionInfo>())
            .ToList();

        return transactions;
    }

    private async Task<List<TradeAttributes>> GetTradesAsync(UserId userId, CancellationToken cancellationToken)
    {
        var userApiKey = await _userSettingsQueryService
            .GetApiKeyAsync(userId, ApiKeyName.BitPanda, cancellationToken);

        if (userApiKey is null)
            throw DomainException.CreateFrom(
                new NoApiKeyProvidedFailure(CryptoExchangeName.BitPanda.GetDescription())
            );

        // A sync is explicitly requested by the user, so it must reach BitPanda every
        // time. The old read-through cache returned trades for up to an hour and kept
        // serving the previous account's data after the API key changed.
        var tradesClient = new TradesClient(CreateAuthorizedClient(userApiKey.Value));
        var tradeResult = await tradesClient.GetAsync(page_size: 100, cancellationToken: cancellationToken);

        return RetrieveBitcoinTrades(tradeResult);
    }

    /// <summary>
    /// Creates a client dedicated to this call. The user's key is written to that
    /// instance's default headers, never to a shared or default client, so one user's
    /// credential cannot leak into another user's request or race with it.
    /// </summary>
    internal HttpClient CreateAuthorizedClient(string apiKey)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(apiKey);

        var client = _httpClientFactory.CreateClient(HttpClientName);
        client.DefaultRequestHeaders.Add(ApiKeyHeaderName, apiKey);
        return client;
    }

    private static List<TradeAttributes> RetrieveBitcoinTrades(TradesResult? tradeResult) =>
        tradeResult?.Data
            .Select(x => x.Attributes)
            .Where(x => x.Cryptocoin_id == CryptoCurrency.Bitcoin.Id.ToString())
            .ToList() ?? [];
}
