using Hodler.Domain.Shared.Models;
using Hodler.Integration.ExternalApis.BitcoinPrices.CurrentBitcoinPrice;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Tests.BitcoinPrices;

public class BitPandaSpotTickerApiClientTests
{
    private const string TickerResponse = """
        {
          "BTC": {
            "EUR": 60000,
            "USD": 65000,
            "CHF": 57000,
            "GBP": 51000,
            "TRY": 2100000,
            "PLN": 260000,
            "HUF": 23000000,
            "CZK": 1500000,
            "NOK": 700000,
            "RON": 300000,
            "SEK": 680000,
            "DKK": 450000
          }
        }
        """;

    [Fact]
    public async Task GetBitcoinPriceCatalogAsync_CalledTwiceWithinExpiry_OnlyCallsTheApiOnce()
    {
        // Arrange
        var handler = new CountingHttpMessageHandler(TickerResponse);
        var httpClient = new HttpClient(handler);
        var sut = new BitPandaSpotTickerApiClient(
            httpClient,
            CreateCache(),
            NullLogger<BitPandaSpotTickerApiClient>.Instance
        );

        // Act
        var first = await sut.GetBitcoinPriceCatalogAsync(CancellationToken.None);
        var second = await sut.GetBitcoinPriceCatalogAsync(CancellationToken.None);

        // Assert
        Assert.Equal(1, handler.RequestCount);
        Assert.Equal(65_000m, first.GetPrice(FiatCurrency.UsDollar).Amount);
        Assert.Equal(65_000m, second.GetPrice(FiatCurrency.UsDollar).Amount);
    }

    [Fact]
    public async Task GetBitcoinPriceCatalogAsync_WithMissingBitcoinTicker_Throws()
    {
        // Arrange
        var handler = new CountingHttpMessageHandler("""{ "ETH": { "USD": 3000 } }""");
        var httpClient = new HttpClient(handler);
        var sut = new BitPandaSpotTickerApiClient(
            httpClient,
            CreateCache(),
            NullLogger<BitPandaSpotTickerApiClient>.Instance
        );

        // Act & Assert
        await Assert.ThrowsAsync<ApplicationException>(
            () => sut.GetBitcoinPriceCatalogAsync(CancellationToken.None)
        );
    }

    private static IDistributedCache CreateCache() =>
        new MemoryDistributedCache(Options.Create(new MemoryDistributedCacheOptions()));

    private sealed class CountingHttpMessageHandler(string json) : HttpMessageHandler
    {
        public int RequestCount { get; private set; }

        protected override Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request,
            CancellationToken cancellationToken
        )
        {
            RequestCount++;

            return Task.FromResult(
                new HttpResponseMessage(System.Net.HttpStatusCode.OK)
                {
                    Content = new StringContent(json, System.Text.Encoding.UTF8, "application/json")
                }
            );
        }
    }
}
