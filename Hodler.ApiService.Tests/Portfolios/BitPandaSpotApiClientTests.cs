using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.BitPanda;

namespace Hodler.ApiService.Tests.Portfolios;

public class BitPandaSpotApiClientTests
{
    [Fact]
    public void CreateAuthorizedClient_PutsTheKeyOnlyOnTheClientForThatCall()
    {
        var factory = new StubHttpClientFactory();
        var sut = new BitPandaSpotApiClient(factory, new Mock<IUserSettingsQueryService>().Object);

        var first = sut.CreateAuthorizedClient("first-user-key");
        var second = sut.CreateAuthorizedClient("second-user-key");

        Assert.NotSame(first, second);
        Assert.Equal(
            ["first-user-key"],
            first.DefaultRequestHeaders.GetValues(BitPandaSpotApiClient.ApiKeyHeaderName)
        );
        Assert.Equal(
            ["second-user-key"],
            second.DefaultRequestHeaders.GetValues(BitPandaSpotApiClient.ApiKeyHeaderName)
        );
    }

    private sealed class StubHttpClientFactory : IHttpClientFactory
    {
        public HttpClient CreateClient(string name) => new();
    }
}
