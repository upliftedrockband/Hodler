using Hodler.ApiService.Hubs;
using Hodler.Domain.Portfolios.Models;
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

    private static (TrackPortfolioSummaryHub hub, Mock<IConnectedPortfolioTracker> tracker, Mock<HubCallerContext> context) CreateHub(
        string connectionId,
        string? portfolioIdQueryParam)
    {
        var tracker = new Mock<IConnectedPortfolioTracker>();
        var hub = new TrackPortfolioSummaryHub(tracker.Object);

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

        hub.Context = contextMock.Object;
        hub.Clients = new Mock<IHubCallerClients>().Object;
        hub.Groups = new Mock<IGroupManager>().Object;

        return (hub, tracker, contextMock);
    }

    [Fact]
    public async Task OnConnectedAsync_WithValidPortfolioId_RegistersConnection()
    {
        // Arrange
        var portfolioGuid = Guid.NewGuid();
        var (hub, tracker, context) = CreateHub("conn-1", portfolioGuid.ToString());

        // Act
        await hub.OnConnectedAsync();

        // Assert
        tracker.Verify(
            t => t.Add("conn-1", It.Is<PortfolioId>(p => p.Value == portfolioGuid)),
            Times.Once);
        context.Verify(c => c.Abort(), Times.Never);
    }

    [Fact]
    public async Task OnConnectedAsync_WithInvalidPortfolioId_DoesNotRegisterConnectionAndAborts()
    {
        // Arrange
        var (hub, tracker, context) = CreateHub("conn-1", "not-a-guid");

        // Act
        await hub.OnConnectedAsync();

        // Assert
        tracker.Verify(t => t.Add(It.IsAny<string>(), It.IsAny<PortfolioId>()), Times.Never);
        context.Verify(c => c.Abort(), Times.Once);
    }

    [Fact]
    public async Task OnConnectedAsync_WithMissingPortfolioId_DoesNotRegisterConnectionAndAborts()
    {
        // Arrange
        var (hub, tracker, context) = CreateHub("conn-1", null);

        // Act
        await hub.OnConnectedAsync();

        // Assert
        tracker.Verify(t => t.Add(It.IsAny<string>(), It.IsAny<PortfolioId>()), Times.Never);
        context.Verify(c => c.Abort(), Times.Once);
    }

    [Fact]
    public async Task OnDisconnectedAsync_RemovesConnection()
    {
        // Arrange
        var (hub, tracker, _) = CreateHub("conn-1", Guid.NewGuid().ToString());

        // Act
        await hub.OnDisconnectedAsync(null);

        // Assert
        tracker.Verify(t => t.Remove("conn-1"), Times.Once);
    }

    [Fact]
    public async Task OnDisconnectedAsync_WithException_StillRemovesConnection()
    {
        // Arrange
        var (hub, tracker, _) = CreateHub("conn-1", Guid.NewGuid().ToString());

        // Act
        await hub.OnDisconnectedAsync(new InvalidOperationException("transport error"));

        // Assert
        tracker.Verify(t => t.Remove("conn-1"), Times.Once);
    }
}
