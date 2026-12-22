using System.Net;
using Hodler.PriceHistoryImport.Sources;

namespace Hodler.ApiService.Tests.Deployment;

public class PriceHistoryCachedHttpClientTests
{
    [Fact]
    public async Task GetStringAsync_RetriesAfterAPerAttemptTimeout()
    {
        var handler = new TimeoutThenSuccessHandler();
        using var client = new CachedHttpClient(
            Path.Combine(Path.GetTempPath(), Guid.NewGuid().ToString("N")),
            useCache: false,
            handler: handler,
            requestTimeout: TimeSpan.FromMilliseconds(25),
            retryDelay: _ => TimeSpan.Zero
        );

        var body = await client.GetStringAsync(
            "https://data.example.test/prices",
            CancellationToken.None
        );

        Assert.Equal("ok", body);
        Assert.Equal(2, handler.Calls);
    }

    [Fact]
    public async Task GetStringAsync_DoesNotRetryCallerCancellation()
    {
        var handler = new HangingHandler();
        using var client = new CachedHttpClient(
            Path.Combine(Path.GetTempPath(), Guid.NewGuid().ToString("N")),
            useCache: false,
            handler: handler,
            requestTimeout: TimeSpan.FromSeconds(30),
            retryDelay: _ => TimeSpan.Zero
        );
        using var cancellation = new CancellationTokenSource(TimeSpan.FromMilliseconds(25));

        await Assert.ThrowsAnyAsync<OperationCanceledException>(
            () => client.GetStringAsync("https://data.example.test/prices", cancellation.Token)
        );

        Assert.Equal(1, handler.Calls);
    }

    private sealed class TimeoutThenSuccessHandler : HttpMessageHandler
    {
        public int Calls { get; private set; }

        protected override async Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request,
            CancellationToken cancellationToken
        )
        {
            Calls++;
            if (Calls == 1)
            {
                await Task.Delay(Timeout.InfiniteTimeSpan, cancellationToken);
            }

            return new HttpResponseMessage(HttpStatusCode.OK)
            {
                Content = new StringContent("ok"),
            };
        }
    }

    private sealed class HangingHandler : HttpMessageHandler
    {
        public int Calls { get; private set; }

        protected override async Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request,
            CancellationToken cancellationToken
        )
        {
            Calls++;
            await Task.Delay(Timeout.InfiniteTimeSpan, cancellationToken);
            return new HttpResponseMessage(HttpStatusCode.OK);
        }
    }
}
