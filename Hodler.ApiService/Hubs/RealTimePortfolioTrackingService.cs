using Hodler.Contracts.Portfolios.PortfolioSummary;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Mapster;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.ApiService.Hubs;

public class RealTimePortfolioTrackingService : BackgroundService
{
    private static readonly TimeSpan UpdateInterval = TimeSpan.FromSeconds(5);
    private readonly IConnectedPortfolioTracker _connectedPortfolioTracker;
    private readonly IHubContext<PriceCatalogHub> _hubContext;
    private readonly IServiceScopeFactory _serviceScopeFactory;

    public RealTimePortfolioTrackingService(
        IHubContext<PriceCatalogHub> hubContext,
        IConnectedPortfolioTracker connectedPortfolioTracker,
        IServiceScopeFactory serviceScopeFactory
    )
    {
        _hubContext = hubContext;
        _connectedPortfolioTracker = connectedPortfolioTracker;
        _serviceScopeFactory = serviceScopeFactory;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var periodicTimer = new PeriodicTimer(UpdateInterval);

        while (!stoppingToken.IsCancellationRequested
               && await periodicTimer.WaitForNextTickAsync(stoppingToken))
        {
            await BroadcastToAllConnectionsAsync(stoppingToken);
        }
    }

    internal async Task BroadcastToAllConnectionsAsync(CancellationToken cancellationToken = default)
    {
        var connections = _connectedPortfolioTracker.GetConnections().ToList();
        var tasks = connections.Select(c => PushPortfolioSummaryAsync(c.Key, c.Value, cancellationToken));
        await Task.WhenAll(tasks);
    }

    private async Task PushPortfolioSummaryAsync(
        string connectionId,
        PortfolioId portfolioId,
        CancellationToken cancellationToken
    )
    {
        try
        {
            await using var scope = _serviceScopeFactory.CreateAsyncScope();
            var portfolioQueryService = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();

            var summary = await portfolioQueryService.GetPortfolioSummaryAsync(portfolioId, cancellationToken);

            if (summary is null)
                return;

            var dto = summary.Adapt<PortfolioSummaryDto>();

            await _hubContext.Clients.Client(connectionId)
                .SendAsync("PortfolioSummaryUpdated", dto, cancellationToken: cancellationToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            // Isolate failures per connection so one error does not affect others.
            _ = ex;
        }
    }
}