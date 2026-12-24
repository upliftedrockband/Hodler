using Hodler.ApiService.Hubs;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Hubs;

public class RealTimePortfolioTrackingServiceTests
{
    private static PortfolioSummaryInfo EmptySummary => PortfolioSummaryInfo.Empty;

    private (
        RealTimePortfolioTrackingService sut,
        Mock<ISingleClientProxy> clientProxy,
        Mock<IPortfolioQueryService> queryService,
        Mock<IFiatAmountCatalog> priceCatalog
        ) Create(IEnumerable<(string connectionId, PortfolioId portfolioId)>? connections = null)
    {
        var trackerMock = new Mock<IConnectedPortfolioTracker>();
        var pairs = connections?.ToList() ?? [];
        trackerMock
            .Setup(t => t.GetConnections())
            .Returns(pairs.Select(p => new KeyValuePair<string, PortfolioId>(p.connectionId, p.portfolioId)));

        var clientProxyMock = new Mock<ISingleClientProxy>();
        clientProxyMock
            .Setup(c => c.SendCoreAsync(It.IsAny<string>(), It.IsAny<object?[]>(), It.IsAny<CancellationToken>()))
            .Returns(Task.CompletedTask);

        var hubClientsMock = new Mock<IHubClients>();
        hubClientsMock
            .Setup(c => c.Client(It.IsAny<string>()))
            .Returns(clientProxyMock.Object);

        var hubContextMock = new Mock<IHubContext<TrackPortfolioSummaryHub>>();
        hubContextMock.Setup(h => h.Clients).Returns(hubClientsMock.Object);

        var queryServiceMock = new Mock<IPortfolioQueryService>();

        var priceCatalogMock = new Mock<IFiatAmountCatalog>();
        priceCatalogMock
            .Setup(c => c.GetPrice(It.IsAny<FiatCurrency>()))
            .Returns(new FiatAmount(50_000m, FiatCurrency.UsDollar));

        var priceProviderMock = new Mock<ICurrentBitcoinPriceProvider>();
        priceProviderMock
            .Setup(p => p.GetBitcoinPriceCatalogAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync(priceCatalogMock.Object);

        var serviceProviderMock = new Mock<IServiceProvider>();
        serviceProviderMock
            .Setup(p => p.GetService(typeof(IPortfolioQueryService)))
            .Returns(queryServiceMock.Object);
        serviceProviderMock
            .Setup(p => p.GetService(typeof(ICurrentBitcoinPriceProvider)))
            .Returns(priceProviderMock.Object);

        var scopeMock = new Mock<IServiceScope>();
        scopeMock.Setup(s => s.ServiceProvider).Returns(serviceProviderMock.Object);

        var scopeFactoryMock = new Mock<IServiceScopeFactory>();
        scopeFactoryMock.Setup(f => f.CreateScope()).Returns(scopeMock.Object);

        var sut = new RealTimePortfolioTrackingService(
            hubContextMock.Object,
            trackerMock.Object,
            scopeFactoryMock.Object,
            NullLogger<RealTimePortfolioTrackingService>.Instance);

        return (sut, clientProxyMock, queryServiceMock, priceCatalogMock);
    }

    [Fact]
    public async Task BroadcastToAllConnectionsAsync_WithNoConnections_SendsNothing()
    {
        // Arrange
        var (sut, clientProxy, _, _) = Create();

        // Act
        await sut.BroadcastToAllConnectionsAsync();

        // Assert
        clientProxy.Verify(
            c => c.SendCoreAsync(It.IsAny<string>(), It.IsAny<object?[]>(), It.IsAny<CancellationToken>()),
            Times.Never);
    }

    [Fact]
    public async Task BroadcastToAllConnectionsAsync_WithConnectedPortfolio_SendsPortfolioSummaryUpdated()
    {
        // Arrange
        var portfolioId = new PortfolioId(Guid.NewGuid());
        var (sut, clientProxy, queryService, priceCatalog) = Create([("conn-1", portfolioId)]);

        queryService
            .Setup(q => q.GetPortfolioSummaryAsync(portfolioId, priceCatalog.Object, It.IsAny<CancellationToken>()))
            .ReturnsAsync(EmptySummary);

        // Act
        await sut.BroadcastToAllConnectionsAsync();

        // Assert
        clientProxy.Verify(
            c => c.SendCoreAsync(
                "PortfolioSummaryUpdated",
                It.Is<object?[]>(args => args.Length == 1),
                It.IsAny<CancellationToken>()),
            Times.Once);
    }

    [Fact]
    public async Task BroadcastToAllConnectionsAsync_WithMultipleConnections_SendsToEach()
    {
        // Arrange
        var portfolioId1 = new PortfolioId(Guid.NewGuid());
        var portfolioId2 = new PortfolioId(Guid.NewGuid());
        var (sut, clientProxy, queryService, priceCatalog) = Create(
            [("conn-1", portfolioId1), ("conn-2", portfolioId2)]);

        queryService
            .Setup(q => q.GetPortfolioSummaryAsync(It.IsAny<PortfolioId>(), priceCatalog.Object, It.IsAny<CancellationToken>()))
            .ReturnsAsync(EmptySummary);

        // Act
        await sut.BroadcastToAllConnectionsAsync();

        // Assert
        clientProxy.Verify(
            c => c.SendCoreAsync("PortfolioSummaryUpdated", It.IsAny<object?[]>(), It.IsAny<CancellationToken>()),
            Times.Exactly(2));
    }

    [Fact]
    public async Task BroadcastToAllConnectionsAsync_WhenSummaryIsNull_DoesNotSendUpdate()
    {
        // Arrange
        var portfolioId = new PortfolioId(Guid.NewGuid());
        var (sut, clientProxy, queryService, priceCatalog) = Create([("conn-1", portfolioId)]);

        queryService
            .Setup(q => q.GetPortfolioSummaryAsync(portfolioId, priceCatalog.Object, It.IsAny<CancellationToken>()))
            .ReturnsAsync((PortfolioSummaryInfo?)null);

        // Act
        await sut.BroadcastToAllConnectionsAsync();

        // Assert
        clientProxy.Verify(
            c => c.SendCoreAsync(It.IsAny<string>(), It.IsAny<object?[]>(), It.IsAny<CancellationToken>()),
            Times.Never);
    }

    [Fact]
    public async Task BroadcastToAllConnectionsAsync_WhenOneConnectionFails_OtherConnectionsStillReceiveUpdates()
    {
        // Arrange
        var failingId = new PortfolioId(Guid.NewGuid());
        var successId = new PortfolioId(Guid.NewGuid());
        var (sut, clientProxy, queryService, priceCatalog) = Create(
            [("conn-fail", failingId), ("conn-ok", successId)]);

        queryService
            .Setup(q => q.GetPortfolioSummaryAsync(failingId, priceCatalog.Object, It.IsAny<CancellationToken>()))
            .ThrowsAsync(new InvalidOperationException("transient error"));

        queryService
            .Setup(q => q.GetPortfolioSummaryAsync(successId, priceCatalog.Object, It.IsAny<CancellationToken>()))
            .ReturnsAsync(EmptySummary);

        // Act — must not throw despite one connection failing
        await sut.BroadcastToAllConnectionsAsync();

        // Assert — the healthy connection still received its update
        clientProxy.Verify(
            c => c.SendCoreAsync("PortfolioSummaryUpdated", It.IsAny<object?[]>(), It.IsAny<CancellationToken>()),
            Times.Once);
    }

    [Fact]
    public async Task PushPortfolioSummaryAsync_OnlyPushesConnectionsTrackingThatPortfolio()
    {
        // Arrange
        var changedPortfolio = new PortfolioId(Guid.NewGuid());
        var otherPortfolio = new PortfolioId(Guid.NewGuid());
        var (sut, clientProxy, queryService, priceCatalog) = Create(
        [
            ("conn-changed", changedPortfolio),
            ("conn-other", otherPortfolio)
        ]);

        queryService
            .Setup(q => q.GetPortfolioSummaryAsync(
                It.IsAny<PortfolioId>(),
                priceCatalog.Object,
                It.IsAny<CancellationToken>()))
            .ReturnsAsync(EmptySummary);

        // Act
        await sut.PushPortfolioSummaryAsync(changedPortfolio);

        // Assert — clients tracking unrelated portfolios must not be notified
        queryService.Verify(
            q => q.GetPortfolioSummaryAsync(
                changedPortfolio,
                priceCatalog.Object,
                It.IsAny<CancellationToken>()),
            Times.Once);
        queryService.Verify(
            q => q.GetPortfolioSummaryAsync(
                otherPortfolio,
                priceCatalog.Object,
                It.IsAny<CancellationToken>()),
            Times.Never);

        clientProxy.Verify(
            c => c.SendCoreAsync(
                "PortfolioSummaryUpdated",
                It.IsAny<object?[]>(),
                It.IsAny<CancellationToken>()),
            Times.Once);
    }

    [Fact]
    public async Task PushPortfolioSummaryAsync_WithNoSubscribedConnection_SendsNothing()
    {
        // Arrange
        var (sut, clientProxy, _, _) = Create([("conn-other", new PortfolioId(Guid.NewGuid()))]);

        // Act
        await sut.PushPortfolioSummaryAsync(new PortfolioId(Guid.NewGuid()));

        // Assert
        clientProxy.Verify(
            c => c.SendCoreAsync(It.IsAny<string>(), It.IsAny<object?[]>(), It.IsAny<CancellationToken>()),
            Times.Never);
    }

    [Fact]
    public async Task PushWalletsUpdatedAsync_OnlyPushesConnectionsTrackingThatPortfolio()
    {
        // Arrange
        var changedPortfolio = new PortfolioId(Guid.NewGuid());
        var otherPortfolio = new PortfolioId(Guid.NewGuid());
        var (sut, clientProxy, _, _) = Create(
        [
            ("conn-changed", changedPortfolio),
            ("conn-other", otherPortfolio)
        ]);

        // Act
        await sut.PushWalletsUpdatedAsync(changedPortfolio);

        // Assert
        clientProxy.Verify(
            c => c.SendCoreAsync(
                "WalletsUpdated",
                It.Is<object?[]>(args => args.Length == 0),
                It.IsAny<CancellationToken>()),
            Times.Once);
    }

    [Fact]
    public async Task PushWalletsUpdatedAsync_WithNoSubscribedConnection_SendsNothing()
    {
        // Arrange
        var (sut, clientProxy, _, _) = Create([("conn-other", new PortfolioId(Guid.NewGuid()))]);

        // Act
        await sut.PushWalletsUpdatedAsync(new PortfolioId(Guid.NewGuid()));

        // Assert
        clientProxy.Verify(
            c => c.SendCoreAsync(It.IsAny<string>(), It.IsAny<object?[]>(), It.IsAny<CancellationToken>()),
            Times.Never);
    }

    [Fact]
    public async Task PushPortfolioChartUpdatedAsync_OnlyPushesConnectionsTrackingThatPortfolio()
    {
        var changedPortfolio = new PortfolioId(Guid.NewGuid());
        var otherPortfolio = new PortfolioId(Guid.NewGuid());
        var (sut, clientProxy, _, _) = Create(
        [
            ("conn-changed", changedPortfolio),
            ("conn-other", otherPortfolio)
        ]);

        await sut.PushPortfolioChartUpdatedAsync(changedPortfolio);

        clientProxy.Verify(
            c => c.SendCoreAsync(
                "PortfolioChartUpdated",
                It.Is<object?[]>(args => args.Length == 0),
                It.IsAny<CancellationToken>()),
            Times.Once);
    }

    [Fact]
    public async Task BroadcastToAllConnectionsAsync_WhenOperationCanceled_PropagatesException()
    {
        // Arrange
        var portfolioId = new PortfolioId(Guid.NewGuid());
        var (sut, _, queryService, priceCatalog) = Create([("conn-1", portfolioId)]);

        queryService
            .Setup(q => q.GetPortfolioSummaryAsync(portfolioId, priceCatalog.Object, It.IsAny<CancellationToken>()))
            .ThrowsAsync(new OperationCanceledException());

        // Act & Assert — OperationCanceledException must not be swallowed
        await Assert.ThrowsAsync<OperationCanceledException>(
            () => sut.BroadcastToAllConnectionsAsync(CancellationToken.None));
    }
}
