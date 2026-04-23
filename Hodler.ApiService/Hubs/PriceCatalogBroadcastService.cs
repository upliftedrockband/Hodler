using Hodler.Contracts.Portfolios.PortfolioSummary;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Users.Models;
using Mapster;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.ApiService.Hubs;

public class PriceCatalogBroadcastService : BackgroundService
{
    private static readonly TimeSpan UpdateInterval = TimeSpan.FromSeconds(5);
    private readonly IConnectedUserTracker _connectedUserTracker;
    private readonly IHubContext<PriceCatalogHub> _hubContext;
    private readonly IServiceScopeFactory _serviceScopeFactory;

    public PriceCatalogBroadcastService(
        IHubContext<PriceCatalogHub> hubContext,
        IConnectedUserTracker connectedUserTracker,
        IServiceScopeFactory serviceScopeFactory
    )
    {
        _hubContext = hubContext;
        _connectedUserTracker = connectedUserTracker;
        _serviceScopeFactory = serviceScopeFactory;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var periodicTimer = new PeriodicTimer(UpdateInterval);

        while (!stoppingToken.IsCancellationRequested
               && await periodicTimer.WaitForNextTickAsync(stoppingToken))
        {
            var connectedUserIds = _connectedUserTracker.GetConnectedUserIds();
            var tasks = connectedUserIds.Select(userId => PushPortfolioSummaryAsync(userId, stoppingToken));
            await Task.WhenAll(tasks);
        }
    }

    private async Task PushPortfolioSummaryAsync(string userId, CancellationToken cancellationToken)
    {
        if (!Guid.TryParse(userId, out var userGuid))
            return;

        try
        {
            await using var scope = _serviceScopeFactory.CreateAsyncScope();
            var portfolioQueryService = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();

            var summary = await portfolioQueryService.GetPortfolioSummaryAsync(
                new UserId(userGuid),
                cancellationToken
            );

            var dto = summary.Adapt<PortfolioSummaryDto>();

            await _hubContext.Clients.User(userId)
                .SendAsync("PortfolioSummaryUpdated", dto, cancellationToken: cancellationToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            // Isolate failures per user so one user's error does not affect others.
            // Logging is intentionally omitted here; add ILogger injection if detailed diagnostics are needed.
            _ = ex;
        }
    }
}