using Hodler.Contracts.Portfolios.PortfolioSummary;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Mapster;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.ApiService.Hubs;

public class RealTimePortfolioTrackingService : BackgroundService
{
    private static readonly TimeSpan UpdateInterval = TimeSpan.FromSeconds(5);
    private readonly IConnectedPortfolioTracker _connectedPortfolioTracker;
    private readonly IHubContext<TrackPortfolioSummaryHub> _hubContext;
    private readonly ILogger<RealTimePortfolioTrackingService> _logger;
    private readonly IServiceScopeFactory _serviceScopeFactory;

    public RealTimePortfolioTrackingService(
        IHubContext<TrackPortfolioSummaryHub> hubContext,
        IConnectedPortfolioTracker connectedPortfolioTracker,
        IServiceScopeFactory serviceScopeFactory,
        ILogger<RealTimePortfolioTrackingService> logger
    )
    {
        _hubContext = hubContext;
        _connectedPortfolioTracker = connectedPortfolioTracker;
        _serviceScopeFactory = serviceScopeFactory;
        _logger = logger;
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

        if (connections.Count == 0)
            return;

        await using var scope = _serviceScopeFactory.CreateAsyncScope();

        var priceProvider = scope.ServiceProvider.GetRequiredService<ICurrentBitcoinPriceProvider>();
        var priceCatalog = await priceProvider.GetBitcoinPriceCatalogAsync(cancellationToken);

        var portfolioQueryService = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();

        var tasks = connections
            .Select(c => PushPortfolioSummaryAsync(c.Key, c.Value, portfolioQueryService, priceCatalog, cancellationToken))
            .ToList();

        await Task.WhenAll(tasks);
    }

    private async Task PushPortfolioSummaryAsync(
        string connectionId,
        PortfolioId portfolioId,
        IPortfolioQueryService portfolioQueryService,
        IFiatAmountCatalog priceCatalog,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var summary = await portfolioQueryService.GetPortfolioSummaryAsync(portfolioId, priceCatalog, cancellationToken);

            if (summary is null)
                return;

            var dto = summary.Adapt<PortfolioSummaryDto>();

            await _hubContext.Clients.Client(connectionId)
                .SendAsync("PortfolioSummaryUpdated", dto, cancellationToken: cancellationToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            _logger.LogWarning(
                ex,
                "Failed to push portfolio summary to connection {ConnectionId} for portfolio {PortfolioId}",
                connectionId,
                portfolioId);
        }
    }
}