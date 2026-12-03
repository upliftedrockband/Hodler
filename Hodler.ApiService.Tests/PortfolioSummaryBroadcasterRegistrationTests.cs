using Hodler.ApiService.Hubs;
using Hodler.Domain.Portfolios.Services;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.ApiService.Tests;

public class PortfolioSummaryBroadcasterRegistrationTests
{
    [Fact]
    public void IPortfolioSummaryBroadcaster_ResolvesToTheSingleTrackedServiceInstance()
    {
        // Arrange
        var services = new ServiceCollection();
        services.AddLogging();
        services.AddSingleton(Mock.Of<IHubContext<TrackPortfolioSummaryHub>>());
        services.AddSingleton<IConnectedPortfolioTracker, ConnectedPortfolioTracker>();

        // Mirrors Program.cs: one tracking service instance backing both the port and the host.
        services.AddSingleton<RealTimePortfolioTrackingService>();
        services.AddSingleton<IPortfolioSummaryBroadcaster>(
            provider => provider.GetRequiredService<RealTimePortfolioTrackingService>());
        services.AddHostedService(
            provider => provider.GetRequiredService<RealTimePortfolioTrackingService>());

        using var provider = services.BuildServiceProvider();

        // Act
        var broadcaster = provider.GetRequiredService<IPortfolioSummaryBroadcaster>();
        var hostedService = provider.GetRequiredService<RealTimePortfolioTrackingService>();

        // Assert
        Assert.IsType<RealTimePortfolioTrackingService>(broadcaster);
        Assert.Same(hostedService, broadcaster);
    }
}
