using System.Net;
using Hodler.Domain.Shared;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice.CoinDesk;
using Hodler.Integration.ExternalApis.Caching;
using Mapster;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Tests.BitcoinPrices;

public class CoinDeskApiClientTests
{
    private static readonly DateOnly StartDate = new(2024, 1, 1);
    private static readonly DateOnly EndDate = new(2024, 1, 10);

    static CoinDeskApiClientTests() =>
        TypeAdapterConfig.GlobalSettings.Scan(typeof(CoinDeskApiClient).Assembly);

    [Fact]
    public async Task GetHistoricalDailyBitcoinPricesAsync_WhenRateLimited_PausesInsteadOfRetryingEveryRequest()
    {
        // Arrange
        var handler = new RecordingHttpMessageHandler(
            _ =>
            {
                var response = new HttpResponseMessage(HttpStatusCode.TooManyRequests)
                {
                    Content = new StringContent(
                        """{"Data":[],"Err":{"type":99,"message":"Rate limit exceeded"}}""",
                        System.Text.Encoding.UTF8,
                        "application/json"
                    )
                };
                response.Headers.TryAddWithoutValidation("x-ratelimit-reset", "3600");
                return response;
            }
        );
        var cache = CreateCache();
        var sut = CreateClient(handler, cache);

        // Act
        var first = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, EndDate, EndDate);
        var requestsAfterFirstCall = handler.RequestCount;
        var second = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, EndDate, EndDate);

        // Assert
        Assert.Empty(first);
        Assert.Empty(second);
        Assert.Equal(1, requestsAfterFirstCall);
        Assert.Equal(1, handler.RequestCount);

        var pausedUntil = await CreateGate(cache).GetPausedUntilAsync("coindesk");
        Assert.NotNull(pausedUntil);
        Assert.True(pausedUntil > DateTimeOffset.UtcNow.AddMinutes(30));
    }

    [Fact]
    public async Task GetHistoricalDailyBitcoinPricesAsync_WhenRateLimitedWithoutResetHeader_UsesTheFallbackCooldown()
    {
        // Arrange
        var handler = new RecordingHttpMessageHandler(
            _ => new HttpResponseMessage(HttpStatusCode.TooManyRequests)
            {
                Content = new StringContent("", System.Text.Encoding.UTF8, "application/json")
            }
        );
        var cache = CreateCache();
        var sut = CreateClient(
            handler,
            cache,
            new Dictionary<string, string?>
            {
                ["ExternalApis:CoinDesk:RateLimitFallbackMinutes"] = "30"
            }
        );

        // Act
        await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, EndDate, EndDate);

        // Assert
        var pausedUntil = await CreateGate(cache).GetPausedUntilAsync("coindesk");
        Assert.NotNull(pausedUntil);
        Assert.InRange(
            pausedUntil.Value,
            DateTimeOffset.UtcNow.AddMinutes(25),
            DateTimeOffset.UtcNow.AddMinutes(35)
        );
    }

    [Fact]
    public async Task GetHistoricalDailyBitcoinPricesAsync_WhenTheBodyReportsARateLimit_PausesToo()
    {
        // Arrange
        var handler = new RecordingHttpMessageHandler(
            _ =>
            {
                var response = new HttpResponseMessage(HttpStatusCode.OK)
                {
                    Content = new StringContent(
                        """{"Data":[],"Err":{"type":99,"message":"You have been hard blocked"}}""",
                        System.Text.Encoding.UTF8,
                        "application/json"
                    )
                };
                response.Headers.TryAddWithoutValidation("x-ratelimit-reset", "7200");
                return response;
            }
        );
        var cache = CreateCache();
        var sut = CreateClient(handler, cache);

        // Act
        var first = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, EndDate, EndDate);
        var second = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, EndDate, EndDate);

        // Assert
        Assert.Empty(first);
        Assert.Empty(second);
        Assert.Equal(1, handler.RequestCount);

        var pausedUntil = await CreateGate(cache).GetPausedUntilAsync("coindesk");
        Assert.NotNull(pausedUntil);
        Assert.True(pausedUntil > DateTimeOffset.UtcNow.AddMinutes(30));
    }

    [Fact]
    public async Task GetHistoricalDailyBitcoinPricesAsync_PagesBackUntilTheStartDateAndDropsOutOfRangeCandles()
    {
        // Arrange
        var pages = new[]
        {
            // First page: the newest candles plus one candle after the requested range.
            new[] { EndDate.AddDays(1), EndDate, EndDate.AddDays(-1), EndDate.AddDays(-2), EndDate.AddDays(-3) },
            new[] { EndDate.AddDays(-4), EndDate.AddDays(-5), EndDate.AddDays(-6), EndDate.AddDays(-7), EndDate.AddDays(-8) },
            new[] { EndDate.AddDays(-9) }
        };
        var handler = new RecordingHttpMessageHandler(
            call => CreateResponse(pages[Math.Min(call, pages.Length - 1)])
        );
        var sut = CreateClient(handler, CreateCache());

        // Act
        var prices = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, StartDate, EndDate);

        // Assert
        Assert.Equal(3, handler.RequestCount);
        Assert.Equal(10, prices.Count);
        Assert.Equal(StartDate, prices.Min(x => x.Date));
        Assert.Equal(EndDate, prices.Max(x => x.Date));
        Assert.DoesNotContain(prices, x => x.Date > EndDate);
        Assert.All(prices, price => Assert.Equal(FiatCurrency.UsDollar, price.Currency));
    }

    [Fact]
    public async Task GetHistoricalDailyBitcoinPricesAsync_WhenAPageIsEmpty_StopsImmediately()
    {
        // Arrange
        var handler = new RecordingHttpMessageHandler(_ => CreateResponse([]));
        var sut = CreateClient(handler, CreateCache());

        // Act
        var prices = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, StartDate, EndDate);

        // Assert
        Assert.Empty(prices);
        Assert.Equal(1, handler.RequestCount);
    }

    [Fact]
    public async Task GetHistoricalDailyBitcoinPricesAsync_ForASingleClosedDay_MakesOneRequest()
    {
        // Arrange
        var handler = new RecordingHttpMessageHandler(_ => CreateResponse([EndDate]));
        var sut = CreateClient(handler, CreateCache());

        // Act
        var prices = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, EndDate, EndDate);

        // Assert
        Assert.Single(prices);
        Assert.Equal(EndDate, prices.Single().Date);
        Assert.Equal(1, handler.RequestCount);
    }

    [Fact]
    public async Task GetHistoricalDailyBitcoinPricesAsync_WithAnInvertedRange_DoesNotCallTheApi()
    {
        // Arrange
        var handler = new RecordingHttpMessageHandler(_ => CreateResponse([EndDate]));
        var sut = CreateClient(handler, CreateCache());

        // Act
        var prices = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, EndDate, StartDate);

        // Assert
        Assert.Empty(prices);
        Assert.Equal(0, handler.RequestCount);
    }

    private static CoinDeskApiClient CreateClient(
        HttpMessageHandler handler,
        IDistributedCache cache,
        Dictionary<string, string?>? settings = null
    )
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(baseSettings(settings))
            .Build();

        return new CoinDeskApiClient(
            NullLogger<CoinDeskApiClient>.Instance,
            new StubHttpClientFactory(handler),
            configuration,
            CreateGate(cache)
        );

        static Dictionary<string, string?> baseSettings(Dictionary<string, string?>? overrides)
        {
            var values = new Dictionary<string, string?>
            {
                ["ExternalApis:CoinDesk:ApiKey"] = "test-api-key",
                ["ExternalApis:CoinDesk:PageRequestIntervalMilliseconds"] = "0",
                ["ExternalApis:CoinDesk:FailureCooldownMinutes"] = "5",
                ["ExternalApis:CoinDesk:RateLimitFallbackMinutes"] = "60"
            };

            if (overrides is null)
                return values;

            foreach (var (key, value) in overrides)
                values[key] = value;

            return values;
        }
    }

    private static ExternalApiQuotaGate CreateGate(IDistributedCache cache) =>
        new(cache, NullLogger<ExternalApiQuotaGate>.Instance);

    private static IDistributedCache CreateCache() =>
        new MemoryDistributedCache(Options.Create(new MemoryDistributedCacheOptions()));

    private static HttpResponseMessage CreateResponse(IReadOnlyCollection<DateOnly> dates)
    {
        var candles = string.Join(
            ",",
            dates.Select(date =>
            {
                var timestamp = date.ToUnixTimeSeconds();

                return $"{{\"TIMESTAMP\":{timestamp},\"INSTRUMENT\":\"BTC-USD\",\"OPEN\":1,\"HIGH\":2,\"LOW\":0.5,\"CLOSE\":1.5,\"VOLUME\":10}}";
            })
        );

        return new HttpResponseMessage(HttpStatusCode.OK)
        {
            Content = new StringContent(
                $"{{\"Data\":[{candles}],\"Err\":{{\"type\":0}}}}",
                System.Text.Encoding.UTF8,
                "application/json"
            )
        };
    }

    private sealed class StubHttpClientFactory(HttpMessageHandler handler) : IHttpClientFactory
    {
        public HttpClient CreateClient(string name) => new(handler, disposeHandler: false);
    }

    private sealed class RecordingHttpMessageHandler(
        Func<int, HttpResponseMessage> responseFactory
    ) : HttpMessageHandler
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
