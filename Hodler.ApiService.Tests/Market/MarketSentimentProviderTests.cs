using System.Net;
using System.Text;
using Hodler.ApiService.Tests.Caching;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Integration.ExternalApis.BitcoinPrices.MarketSentiment;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Market;

public class MarketSentimentProviderTests
{
    // timestamp 1796169600 is 2026-12-02T00:00:00Z; the publisher reports ~12 hours
    // until the next value.
    private const string Payload =
        """
        {
          "name": "Fear and Greed Index",
          "data": [
            {
              "value": "12",
              "value_classification": "Extreme Fear",
              "timestamp": "1796169600",
              "time_until_update": "43866"
            }
          ],
          "metadata": { "error": null }
        }
        """;

    [Fact]
    public async Task GetLatestAsync_WhenNotCached_FetchesTheIndexAndCachesUntilTheNextUpdate()
    {
        var handler = new StubHttpMessageHandler(_ => Json(HttpStatusCode.OK, Payload));
        var cache = new RecordingDistributedCache();
        var sut = CreateProvider(handler, cache);

        var reading = await sut.GetLatestAsync();

        Assert.NotNull(reading);
        Assert.Equal(12, reading.Value);
        Assert.Equal(MarketSentimentBand.ExtremeFear, reading.Band);
        Assert.Equal(DateTimeOffset.FromUnixTimeSeconds(1796169600), reading.UpdatedAt);
        Assert.NotNull(reading.NextUpdateAt);
        Assert.InRange(
            reading.NextUpdateAt!.Value,
            DateTimeOffset.UtcNow.AddSeconds(43866 - 60),
            DateTimeOffset.UtcNow.AddSeconds(43866)
        );

        Assert.Equal(1, handler.RequestCount);
        Assert.Equal(
            AlternativeMeMarketSentimentProvider.DefaultUrl,
            handler.RequestUris[0]
        );
        Assert.Equal(1, cache.WriteCount);
        Assert.InRange(
            cache.LastOptions!.AbsoluteExpirationRelativeToNow!.Value,
            TimeSpan.FromSeconds(43866 - 60),
            TimeSpan.FromSeconds(43866)
        );
    }

    [Fact]
    public async Task GetLatestAsync_WhenCached_ServesTheReadingWithoutCallingTheApi()
    {
        var handler = new StubHttpMessageHandler(_ => Json(HttpStatusCode.OK, Payload));
        var sut = CreateProvider(handler, new RecordingDistributedCache());

        await sut.GetLatestAsync();
        var reading = await sut.GetLatestAsync();

        Assert.NotNull(reading);
        Assert.Equal(12, reading.Value);
        Assert.Equal(1, handler.RequestCount);
    }

    [Fact]
    public async Task GetLatestAsync_WhenTheApiFails_ReturnsNullInsteadOfThrowing()
    {
        var handler = new StubHttpMessageHandler(_ => Json(HttpStatusCode.InternalServerError, "{}"));
        var cache = new RecordingDistributedCache();
        var sut = CreateProvider(handler, cache);

        var reading = await sut.GetLatestAsync();

        Assert.Null(reading);
        Assert.Equal(0, cache.WriteCount);
    }

    [Fact]
    public async Task GetLatestAsync_WhenTheScoreIsUnreadable_ReturnsNull()
    {
        var payload = Payload.Replace("\"value\": \"12\"", "\"value\": \"not-a-number\"");
        var handler = new StubHttpMessageHandler(_ => Json(HttpStatusCode.OK, payload));
        var sut = CreateProvider(handler, new RecordingDistributedCache());

        Assert.Null(await sut.GetLatestAsync());
    }

    [Fact]
    public async Task GetLatestAsync_WithoutATimeUntilUpdate_CachesForTheFallbackHour()
    {
        var payload = Payload.Replace("\"time_until_update\": \"43866\"", "\"time_until_update\": null");
        var handler = new StubHttpMessageHandler(_ => Json(HttpStatusCode.OK, payload));
        var cache = new RecordingDistributedCache();
        var sut = CreateProvider(handler, cache);

        var reading = await sut.GetLatestAsync();

        Assert.NotNull(reading);
        Assert.Null(reading.NextUpdateAt);
        Assert.Equal(
            AlternativeMeMarketSentimentProvider.FallbackLifetime,
            cache.LastOptions!.AbsoluteExpirationRelativeToNow
        );
    }

    private static AlternativeMeMarketSentimentProvider CreateProvider(
        HttpMessageHandler handler,
        IDistributedCache cache
    )
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(
                new Dictionary<string, string?>
                {
                    [AlternativeMeMarketSentimentProvider.UrlConfigurationPath] =
                        AlternativeMeMarketSentimentProvider.DefaultUrl,
                }
            )
            .Build();

        return new AlternativeMeMarketSentimentProvider(
            new StubHttpClientFactory(handler),
            cache,
            configuration,
            NullLogger<AlternativeMeMarketSentimentProvider>.Instance
        );
    }

    private static HttpResponseMessage Json(HttpStatusCode status, string body) =>
        new(status)
        {
            Content = new StringContent(body, Encoding.UTF8, "application/json"),
        };

    private sealed class StubHttpClientFactory(HttpMessageHandler handler) : IHttpClientFactory
    {
        public HttpClient CreateClient(string name) => new(handler, disposeHandler: false);
    }

    private sealed class StubHttpMessageHandler(Func<int, HttpResponseMessage> responseFactory)
        : HttpMessageHandler
    {
        public int RequestCount { get; private set; }

        public List<string> RequestUris { get; } = [];

        protected override Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request,
            CancellationToken cancellationToken
        )
        {
            RequestUris.Add(request.RequestUri?.ToString() ?? string.Empty);

            var response = responseFactory(RequestCount);
            RequestCount++;

            return Task.FromResult(response);
        }
    }
}
