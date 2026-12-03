using System.Net.Http.Json;
using System.Text.Json.Serialization;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.ExternalApis.Caching;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.ExternalApis.BitcoinPrices.CurrentBitcoinPrice;

public class BlockchainInfoCurrentBitcoinPriceProvider : ICurrentBitcoinPriceProvider
{
    private const string BlockchainInfoUrl = "https://blockchain.info";
    private const string BitcoinTickerCacheKey = "external-apis:blockchaininfo:ticker:bitcoin";

    private readonly HttpClient _httpClient;
    private readonly IDistributedCache _cache;
    private readonly ILogger<BlockchainInfoCurrentBitcoinPriceProvider> _logger;

    public BlockchainInfoCurrentBitcoinPriceProvider(
        HttpClient httpClient,
        IDistributedCache cache,
        ILogger<BlockchainInfoCurrentBitcoinPriceProvider> logger
    )
    {
        _httpClient = httpClient;
        _cache = cache;
        _logger = logger;
    }

    public async Task<FiatAmount> GetCurrentBitcoinPriceInAmericanDollarsAsync(CancellationToken cancellationToken)
    {
        var priceCatalog = await GetBitcoinPriceCatalogAsync(cancellationToken);

        return priceCatalog.GetPrice(FiatCurrency.UsDollar);
    }


    public async Task<IFiatAmountCatalog> GetBitcoinPriceCatalogAsync(CancellationToken cancellationToken = default)
    {
        var bitcoinPrice = await _cache.GetOrCreateAsync(
            BitcoinTickerCacheKey,
            async token =>
            {
                var response = await _httpClient.GetFromJsonAsync<BlockchainInfoTickerResponse[]>(
                    $"{BlockchainInfoUrl}/ticker",
                    token
                );

                if (response is null || response.Length == 0)
                {
                    _logger.LogError("Failed to fetch Bitcoin price catalog from Blockchain.info");
                    throw new ApplicationException("Bitcoin price catalog is empty or not available.");
                }

                return response.ToDictionary(ticker => ticker.Symbol, ticker => (decimal)ticker.Last);
            },
            cancellationToken,
            logger: _logger
        );

        if (bitcoinPrice is null || bitcoinPrice.Count == 0)
        {
            _logger.LogError("Bitcoin price catalog from Blockchain.info is empty");
            throw new ApplicationException("Bitcoin price catalog is empty or not available.");
        }

        var bitcoinPriceCatalog = new FiatAmountCatalog(
            IFiatAmountCatalog.SupportedFiatCurrencies
                .Where(fiatCurrency => bitcoinPrice.ContainsKey(fiatCurrency.Ticker))
                .Select(fiatCurrency => new FiatAmount(bitcoinPrice[fiatCurrency.Ticker], fiatCurrency))
                .ToList()
        );

        return bitcoinPriceCatalog;
    }

    public async Task<FiatAmount> GetCurrentBitcoinPriceAsync(FiatCurrency displayCurrency, CancellationToken cancellationToken)
    {
        var priceCatalog = await GetBitcoinPriceCatalogAsync(cancellationToken);

        return priceCatalog.GetPrice(displayCurrency);
    }

    private class BlockchainInfoTickerResponse
    {
        [JsonPropertyName("15m")]
        public double The15M { get; set; }

        [JsonPropertyName("last")]
        public double Last { get; set; }

        [JsonPropertyName("buy")]
        public double Buy { get; set; }

        [JsonPropertyName("sell")]
        public double Sell { get; set; }

        [JsonPropertyName("symbol")]
        public string Symbol { get; set; } = string.Empty;
    }
}