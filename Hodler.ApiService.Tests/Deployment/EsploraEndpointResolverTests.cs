using Hodler.ApiService.Deployment;

namespace Hodler.ApiService.Tests.Deployment;

public class EsploraEndpointResolverTests
{
    [Fact]
    public async Task ResolveAsync_ExplicitCustomUrlWinsWithoutProbing()
    {
        var probed = false;

        var result = await EsploraEndpointResolver.ResolveAsync(
            "https://esplora.example.com/api/",
            autoDetect: true,
            ["http://mempool:3000/api"],
            (_, _) =>
            {
                probed = true;
                return Task.FromResult(true);
            }
        );

        Assert.Equal("https://esplora.example.com/api", result);
        Assert.False(probed);
    }

    [Fact]
    public async Task ResolveAsync_PrefersAnAnsweringLocalInstanceOverThePublicDefault()
    {
        var result = await EsploraEndpointResolver.ResolveAsync(
            EsploraEndpointResolver.PublicDefault,
            autoDetect: true,
            ["http://first:3000/api", "http://second:3000/api"],
            (url, _) => Task.FromResult(url == "http://second:3000/api")
        );

        Assert.Equal("http://second:3000/api", result);
    }

    [Fact]
    public async Task ResolveAsync_FallsBackToThePublicDefaultWhenNoLocalInstanceAnswers()
    {
        var result = await EsploraEndpointResolver.ResolveAsync(
            EsploraEndpointResolver.PublicDefault,
            autoDetect: true,
            ["http://mempool:3000/api"],
            (_, _) => Task.FromResult(false)
        );

        Assert.Equal(EsploraEndpointResolver.PublicDefault, result);
    }

    [Fact]
    public async Task ResolveAsync_DisablingDetectionUsesTheConfiguredOrPublicDefault()
    {
        var probed = false;

        var result = await EsploraEndpointResolver.ResolveAsync(
            null,
            autoDetect: false,
            ["http://mempool:3000/api"],
            (_, _) =>
            {
                probed = true;
                return Task.FromResult(true);
            }
        );

        Assert.Equal(EsploraEndpointResolver.PublicDefault, result);
        Assert.False(probed);
    }

    [Fact]
    public async Task ResolveAsync_AProbeFailureDoesNotPreventAnotherLocalCandidate()
    {
        var result = await EsploraEndpointResolver.ResolveAsync(
            null,
            autoDetect: true,
            ["http://broken:3000/api", "http://working:3000/api"],
            (url, _) =>
                url == "http://broken:3000/api"
                    ? throw new HttpRequestException("connection refused")
                    : Task.FromResult(true)
        );

        Assert.Equal("http://working:3000/api", result);
    }
}
