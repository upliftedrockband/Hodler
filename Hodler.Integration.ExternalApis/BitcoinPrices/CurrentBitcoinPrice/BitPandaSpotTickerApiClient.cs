using System.Net.Http.Json;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.ExternalApis.Caching;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.ExternalApis.BitcoinPrices.CurrentBitcoinPrice;

public class BitPandaSpotTickerApiClient : IBitPandaTickerApiClient
{
    private const string TickerUri = "https://api.bitpanda.com/v1/ticker";
    private const string BitcoinTickerCacheKey = "external-apis:bitpanda:ticker:bitcoin";

    private readonly HttpClient _httpClient;
    private readonly IDistributedCache _cache;
    private readonly ILogger<BitPandaSpotTickerApiClient> _logger;

    public BitPandaSpotTickerApiClient(
        HttpClient httpClient,
        IDistributedCache cache,
        ILogger<BitPandaSpotTickerApiClient> logger
    )
    {
        _httpClient = httpClient;
        _cache = cache;
        _logger = logger;
    }

    public async Task<IFiatAmountCatalog> GetBitcoinPriceCatalogAsync(CancellationToken cancellationToken)
    {
        // The ticker is polled by every connected portfolio; a 20 second distributed cache keeps the
        // upstream call rate flat regardless of how many clients are being pushed to.
        var ticker = await _cache.GetOrCreateAsync(
            BitcoinTickerCacheKey,
            token => _httpClient.GetFromJsonAsync<Dictionary<string, Dictionary<string, decimal>>>(
                TickerUri,
                token
            ),
            cancellationToken,
            logger: _logger
        );

        if (ticker is null || !ticker.TryGetValue(CryptoCurrency.Bitcoin.Ticker, out var bitcoinPrice))
        {
            throw new ApplicationException("Bitcoin price not found in API response.");
        }

        var bitcoinPriceCatalog = new FiatAmountCatalog(
            IFiatAmountCatalog.SupportedFiatCurrencies
                .Select(fiatCurrency => new FiatAmount(bitcoinPrice[fiatCurrency.Ticker], fiatCurrency))
                .ToList()
        );

        return bitcoinPriceCatalog;
    }
}
