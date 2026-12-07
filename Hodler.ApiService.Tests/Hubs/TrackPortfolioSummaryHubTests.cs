using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Hodler.ApiService.Hubs;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Users.Models;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Http.Connections.Features;
using Microsoft.AspNetCore.Http.Features;
using Microsoft.AspNetCore.SignalR;

namespace Hodler.ApiService.Tests.Hubs;

public class TrackPortfolioSummaryHubTests
{
    private sealed class FakeHttpContextFeature : IHttpContextFeature
    {
        public HttpContext? HttpContext { get; set; }
    }

    private sealed record HubHarness(
        TrackPortfolioSummaryHub Hub,
        Mock<IConnectedPortfolioTracker> Tracker,
        Mock<IPortfolioQueryService> PortfolioQueryService,
        Mock<HubCallerContext> Context
    );

    private static HubHarness CreateHub(
        string connectionId,
        Guid? authenticatedUserId,
        Guid? ownedPortfolioId,
        string? portfolioIdQueryParam
    )
    {
        var tracker = new Mock<IConnectedPortfolioTracker>();
        var portfolioQueryService = new Mock<IPortfolioQueryService>();

        if (ownedPortfolioId is not null)
        {
            var portfolio = new Mock<IPortfolio>();
            portfolio.SetupGet(p => p.Id).Returns(new PortfolioId(ownedPortfolioId.Value));

            portfolioQueryService
                .Setup(q => q.FindPortfolioAsync(
                    It.IsAny<UserId>(),
                    It.IsAny<CancellationToken>()
                ))
                .ReturnsAsync(portfolio.Object);
        }
        else
        {
            portfolioQueryService
                .Setup(q => q.FindPortfolioAsync(
                    It.IsAny<UserId>(),
                    It.IsAny<CancellationToken>()
                ))
                .ReturnsAsync((IPortfolio?)null);
        }

        var hub = new TrackPortfolioSummaryHub(tracker.Object, portfolioQueryService.Object);

        var httpContext = new DefaultHttpContext();
        if (portfolioIdQueryParam is not null)
            httpContext.Request.QueryString = new QueryString($"?portfolioId={portfolioIdQueryParam}");

        // In .NET 9+ SignalR, GetHttpContext() resolves IHttpContextFeature from
        // Microsoft.AspNetCore.Http.Connections.Features namespace.
        var features = new FeatureCollection();
        features.Set<IHttpContextFeature>(new FakeHttpContextFeature { HttpContext = httpContext });

        var contextMock = new Mock<HubCallerContext>();
        contextMock.Setup(c => c.ConnectionId).Returns(connectionId);
        contextMock.Setup(c => c.Features).Returns(features);
        contextMock.Setup(c => c.ConnectionAborted).Returns(CancellationToken.None);
        contextMock.Setup(c => c.User).Returns(CreatePrincipal(authenticatedUserId));

        hub.Context = contextMock.Object;
        hub.Clients = new Mock<IHubCallerClients>().Object;
        hub.Groups = new Mock<IGroupManager>().Object;

        return new HubHarness(hub, tracker, portfolioQueryService, contextMock);
    }

    private static ClaimsPrincipal CreatePrincipal(Guid? userId)
    {
        if (userId is null)
            return new ClaimsPrincipal(new ClaimsIdentity());

        return new ClaimsPrincipal(
            new ClaimsIdentity(
                [new Claim(JwtRegisteredClaimNames.Sub, userId.Value.ToString())],
                "Bearer"
            )
        );
    }

    [Fact]
    public async Task OnConnectedAsync_WithMissingSubject_AbortsWithoutQueryingPortfolios()
    {
        // Arrange
        var harness = CreateHub("conn-1", authenticatedUserId: null, ownedPortfolioId: Guid.NewGuid(), null);

        // Act
        await harness.Hub.OnConnectedAsync();

        // Assert
        harness.Tracker.Verify(t => t.Add(It.IsAny<string>(), It.IsAny<PortfolioId>()), Times.Never);
        harness.PortfolioQueryService.Verify(
            q => q.FindPortfolioAsync(It.IsAny<UserId>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
        harness.Context.Verify(c => c.Abort(), Times.Once);
    }

    [Fact]
    public async Task OnConnectedAsync_WhenTheUserHasNoPortfolio_AbortsWithoutRegistering()
    {
        // Arrange
        var harness = CreateHub("conn-1", Guid.NewGuid(), ownedPortfolioId: null, null);

        // Act
        await harness.Hub.OnConnectedAsync();

        // Assert
        harness.Tracker.Verify(t => t.Add(It.IsAny<string>(), It.IsAny<PortfolioId>()), Times.Never);
        harness.Context.Verify(c => c.Abort(), Times.Once);
    }

    [Fact]
    public async Task OnConnectedAsync_SubscribesTheConnectionToTheAuthenticatedUsersPortfolio()
    {
        // Arrange
        var portfolioId = Guid.NewGuid();
        var harness = CreateHub("conn-1", Guid.NewGuid(), portfolioId, null);

        // Act
        await harness.Hub.OnConnectedAsync();

        // Assert
        harness.Tracker.Verify(
            t => t.Add("conn-1", It.Is<PortfolioId>(p => p.Value == portfolioId)),
            Times.Once
        );
        harness.Context.Verify(c => c.Abort(), Times.Never);
    }

    [Fact]
    public async Task OnConnectedAsync_WithMatchingPortfolioIdQuery_RegistersConnection()
    {
        // Arrange
        var portfolioId = Guid.NewGuid();
        var harness = CreateHub("conn-1", Guid.NewGuid(), portfolioId, portfolioId.ToString());

        // Act
        await harness.Hub.OnConnectedAsync();

        // Assert
        harness.Tracker.Verify(
            t => t.Add("conn-1", It.Is<PortfolioId>(p => p.Value == portfolioId)),
            Times.Once
        );
        harness.Context.Verify(c => c.Abort(), Times.Never);
    }

    [Fact]
    public async Task OnConnectedAsync_WithAnotherUsersPortfolioId_AbortsWithoutRegistering()
    {
        // Arrange
        var harness = CreateHub("conn-1", Guid.NewGuid(), Guid.NewGuid(), Guid.NewGuid().ToString());

        // Act
        await harness.Hub.OnConnectedAsync();

        // Assert
        harness.Tracker.Verify(t => t.Add(It.IsAny<string>(), It.IsAny<PortfolioId>()), Times.Never);
        harness.Context.Verify(c => c.Abort(), Times.Once);
    }

    [Fact]
    public async Task OnConnectedAsync_WithMalformedPortfolioId_AbortsWithoutRegistering()
    {
        // Arrange
        var harness = CreateHub("conn-1", Guid.NewGuid(), Guid.NewGuid(), "not-a-guid");

        // Act
        await harness.Hub.OnConnectedAsync();

        // Assert
        harness.Tracker.Verify(t => t.Add(It.IsAny<string>(), It.IsAny<PortfolioId>()), Times.Never);
        harness.Context.Verify(c => c.Abort(), Times.Once);
    }

    [Fact]
    public async Task OnDisconnectedAsync_RemovesConnection()
    {
        // Arrange
        var harness = CreateHub("conn-1", Guid.NewGuid(), Guid.NewGuid(), null);

        // Act
        await harness.Hub.OnDisconnectedAsync(null);

        // Assert
        harness.Tracker.Verify(t => t.Remove("conn-1"), Times.Once);
    }

    [Fact]
    public async Task OnDisconnectedAsync_WithException_StillRemovesConnection()
    {
        // Arrange
        var harness = CreateHub("conn-1", Guid.NewGuid(), Guid.NewGuid(), null);

        // Act
        await harness.Hub.OnDisconnectedAsync(new InvalidOperationException("transport error"));

        // Assert
        harness.Tracker.Verify(t => t.Remove("conn-1"), Times.Once);
    }
}
