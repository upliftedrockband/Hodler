using Hodler.Contracts.Portfolios.PortfolioSummary;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Mapster;
using Microsoft.AspNetCore.SignalR;

namespace Hodler.ApiService.Hubs;

public class RealTimePortfolioTrackingService(
    IHubContext<TrackPortfolioSummaryHub> hubContext,
    IConnectedPortfolioTracker connectedPortfolioTracker,
    IServiceScopeFactory serviceScopeFactory,
    ILogger<RealTimePortfolioTrackingService> logger)
    : BackgroundService
{
    private static readonly TimeSpan UpdateInterval = TimeSpan.FromSeconds(30);

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        try
        {
            using var periodicTimer = new PeriodicTimer(UpdateInterval);

            while (!stoppingToken.IsCancellationRequested
                   && await periodicTimer.WaitForNextTickAsync(stoppingToken))
            {
                await BroadcastToAllConnectionsAsync(stoppingToken);
            }
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Unhandled error in {ServiceName} background service. Retrying after delay.", nameof(RealTimePortfolioTrackingService));
            await Task.Delay(UpdateInterval, stoppingToken);
        }
    }

    internal async Task BroadcastToAllConnectionsAsync(CancellationToken cancellationToken = default)
    {
        var connections = connectedPortfolioTracker.GetConnections().ToList();

        if (connections.Count == 0)
            return;

        await using var priceScope = serviceScopeFactory.CreateAsyncScope();
        var priceProvider = priceScope.ServiceProvider.GetRequiredService<ICurrentBitcoinPriceProvider>();
        var priceCatalog = await priceProvider.GetBitcoinPriceCatalogAsync(cancellationToken);

        var tasks = connections
            .Select(c => PushPortfolioSummaryAsync(c.Key, c.Value, priceCatalog, cancellationToken))
            .ToList();

        await Task.WhenAll(tasks);
    }

    private async Task PushPortfolioSummaryAsync(
        string connectionId,
        PortfolioId portfolioId,
        IFiatAmountCatalog priceCatalog,
        CancellationToken cancellationToken
    )
    {
        try
        {
            await using var scope = serviceScopeFactory.CreateAsyncScope();
            var portfolioQueryService = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();

            var summary = await portfolioQueryService.GetPortfolioSummaryAsync(portfolioId, priceCatalog, cancellationToken);

            if (summary is null)
                return;

            var dto = summary.Adapt<PortfolioSummaryDto>();

            await hubContext.Clients.Client(connectionId)
                .SendAsync("PortfolioSummaryUpdated", dto, cancellationToken: cancellationToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            logger.LogWarning(
                ex,
                "Failed to push portfolio summary to connection {ConnectionId} for portfolio {PortfolioId}",
                connectionId,
                portfolioId);
        }
    }
}