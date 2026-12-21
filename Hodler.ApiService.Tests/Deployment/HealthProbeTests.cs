using System.Net;
using Hodler.ApiService.Deployment;

namespace Hodler.ApiService.Tests.Deployment;

public class HealthProbeTests
{
    private static Func<string, string?> Env(params (string Key, string Value)[] values)
    {
        var map = values.ToDictionary(value => value.Key, value => value.Value);
        return key => map.GetValueOrDefault(key);
    }

    [Fact]
    public void IsRequested_OnlyForTheHealthcheckArgument()
    {
        Assert.True(HealthProbe.IsRequested(["--healthcheck"]));
        Assert.False(HealthProbe.IsRequested([]));
        Assert.False(HealthProbe.IsRequested(["--urls", "http://+:8080"]));
    }

    [Theory]
    [InlineData(null, null, 8080)]
    [InlineData(null, "5469", 5469)]
    [InlineData(null, "8081;8082", 8081)]
    [InlineData("10000", "5469", 10000)]
    [InlineData("not-a-port", "5469", 5469)]
    public void ResolvePort_FollowsTheSameOrderAsKestrel(string? port, string? httpPorts, int expected)
    {
        var values = new List<(string, string)>();
        if (port is not null) values.Add(("PORT", port));
        if (httpPorts is not null) values.Add(("ASPNETCORE_HTTP_PORTS", httpPorts));

        Assert.Equal(expected, HealthProbe.ResolvePort(Env(values.ToArray())));
    }

    [Theory]
    [InlineData(HttpStatusCode.OK, 0)]
    [InlineData(HttpStatusCode.ServiceUnavailable, 1)]
    public async Task RunAsync_MapsTheHealthResponseToAnExitCode(HttpStatusCode status, int expected)
    {
        var handler = new StubHandler(_ => new HttpResponseMessage(status));

        var exitCode = await HealthProbe.RunAsync(Env(("ASPNETCORE_HTTP_PORTS", "5469")), handler);

        Assert.Equal(expected, exitCode);
        Assert.Equal("http://127.0.0.1:5469/health", handler.LastRequest!.ToString());
    }

    [Fact]
    public async Task RunAsync_FailsWhenNothingListens()
    {
        var handler = new StubHandler(_ => throw new HttpRequestException("connection refused"));

        Assert.Equal(1, await HealthProbe.RunAsync(Env(), handler));
    }

    private sealed class StubHandler(Func<HttpRequestMessage, HttpResponseMessage> respond) : HttpMessageHandler
    {
        public Uri? LastRequest { get; private set; }

        protected override Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request,
            CancellationToken cancellationToken
        )
        {
            LastRequest = request.RequestUri;
            return Task.FromResult(respond(request));
        }
    }
}
