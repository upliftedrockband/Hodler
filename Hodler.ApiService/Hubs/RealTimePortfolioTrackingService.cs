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
    : BackgroundService, IPortfolioSummaryBroadcaster
{
    private static readonly TimeSpan UpdateInterval = TimeSpan.FromSeconds(30);

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var periodicTimer = new PeriodicTimer(UpdateInterval);

        try
        {
            while (await periodicTimer.WaitForNextTickAsync(stoppingToken))
            {
                // One failed broadcast (database or price source briefly unavailable) must not
                // end live updates for the rest of the process lifetime.
                try
                {
                    await BroadcastToAllConnectionsAsync(stoppingToken);
                }
                catch (Exception ex) when (ex is not OperationCanceledException || !stoppingToken.IsCancellationRequested)
                {
                    logger.LogError(
                        "Broadcasting portfolio summaries failed ({ExceptionType}); retrying on the next tick.",
                        ex.GetType().Name
                    );
                }
            }
        }
        catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
        {
            // Host is stopping.
        }
    }

    public async Task BroadcastToAllConnectionsAsync(CancellationToken cancellationToken = default)
    {
        var connections = connectedPortfolioTracker.GetConnections().ToList();

        if (connections.Count == 0)
            return;

        var priceCatalog = await GetPriceCatalogAsync(cancellationToken);

        var tasks = connections
            .Select(c => PushPortfolioSummaryToConnectionAsync(c.Key, c.Value, priceCatalog, cancellationToken))
            .ToList();

        await Task.WhenAll(tasks);
    }

    /// <summary>
    /// Pushes the summary of a single portfolio to the clients subscribed to it, leaving clients
    /// tracking other portfolios untouched.
    /// </summary>
    public async Task PushPortfolioSummaryAsync(
        PortfolioId portfolioId,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(portfolioId);

        var connections = connectedPortfolioTracker
            .GetConnections()
            .Where(c => c.Value.Value == portfolioId.Value)
            .ToList();

        if (connections.Count == 0)
            return;

        var priceCatalog = await GetPriceCatalogAsync(cancellationToken);

        var tasks = connections
            .Select(c => PushPortfolioSummaryToConnectionAsync(c.Key, c.Value, priceCatalog, cancellationToken))
            .ToList();

        await Task.WhenAll(tasks);
    }

    /// <summary>
    /// Notifies the clients tracking a portfolio that its wallet list changed, leaving clients
    /// tracking other portfolios untouched.
    /// </summary>
    public async Task PushWalletsUpdatedAsync(
        PortfolioId portfolioId,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(portfolioId);

        var connections = connectedPortfolioTracker
            .GetConnections()
            .Where(c => c.Value.Value == portfolioId.Value)
            .ToList();

        if (connections.Count == 0)
            return;

        var tasks = connections
            .Select(c => PushWalletsUpdatedToConnectionAsync(c.Key, portfolioId, cancellationToken))
            .ToList();

        await Task.WhenAll(tasks);
    }

    /// <summary>
    /// Notifies the clients tracking a portfolio that the value chart inputs changed, leaving
    /// clients tracking other portfolios untouched. Only sent for successful syncs of wallets
    /// whose transactions count as investments.
    /// </summary>
    public async Task PushPortfolioChartUpdatedAsync(
        PortfolioId portfolioId,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(portfolioId);

        var connections = connectedPortfolioTracker
            .GetConnections()
            .Where(c => c.Value.Value == portfolioId.Value)
            .ToList();

        if (connections.Count == 0)
            return;

        var tasks = connections
            .Select(c => PushPortfolioChartUpdatedToConnectionAsync(c.Key, portfolioId, cancellationToken))
            .ToList();

        await Task.WhenAll(tasks);
    }

    private async Task<IFiatAmountCatalog> GetPriceCatalogAsync(CancellationToken cancellationToken)
    {
        await using var priceScope = serviceScopeFactory.CreateAsyncScope();
        var priceProvider = priceScope.ServiceProvider.GetRequiredService<ICurrentBitcoinPriceProvider>();
        return await priceProvider.GetBitcoinPriceCatalogAsync(cancellationToken);
    }

    private async Task PushPortfolioSummaryToConnectionAsync(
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
                "Failed to push portfolio summary to connection {ConnectionId} for portfolio {PortfolioId} ({ExceptionType})",
                connectionId,
                portfolioId,
                ex.GetType().Name);
        }
    }

    private async Task PushWalletsUpdatedToConnectionAsync(
        string connectionId,
        PortfolioId portfolioId,
        CancellationToken cancellationToken
    )
    {
        try
        {
            await hubContext.Clients.Client(connectionId)
                .SendAsync("WalletsUpdated", cancellationToken: cancellationToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            logger.LogWarning(
                "Failed to push wallets-updated to connection {ConnectionId} for portfolio {PortfolioId} ({ExceptionType})",
                connectionId,
                portfolioId,
                ex.GetType().Name);
        }
    }

    private async Task PushPortfolioChartUpdatedToConnectionAsync(
        string connectionId,
        PortfolioId portfolioId,
        CancellationToken cancellationToken
    )
    {
        try
        {
            await hubContext.Clients.Client(connectionId)
                .SendAsync("PortfolioChartUpdated", cancellationToken: cancellationToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            logger.LogWarning(
                "Failed to push chart-updated to connection {ConnectionId} for portfolio {PortfolioId} ({ExceptionType})",
                connectionId,
                portfolioId,
                ex.GetType().Name);
        }
    }
}