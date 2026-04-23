using Hodler.Domain.Portfolios.Models;
using Microsoft.AspNetCore.SignalR;

namespace Hodler.ApiService.Hubs;

public class PriceCatalogHub : Hub
{
    private readonly IConnectedPortfolioTracker _connectedPortfolioTracker;

    public PriceCatalogHub(IConnectedPortfolioTracker connectedPortfolioTracker)
    {
        _connectedPortfolioTracker = connectedPortfolioTracker;
    }

    public override Task OnConnectedAsync()
    {
        var portfolioIdParam = Context.GetHttpContext()?.Request.Query["portfolioId"].ToString();

        if (!Guid.TryParse(portfolioIdParam, out var portfolioGuid))
        {
            Context.Abort();
            return Task.CompletedTask;
        }

        _connectedPortfolioTracker.Add(Context.ConnectionId, new PortfolioId(portfolioGuid));

        return base.OnConnectedAsync();
    }

    public override Task OnDisconnectedAsync(Exception? exception)
    {
        _connectedPortfolioTracker.Remove(Context.ConnectionId);

        return base.OnDisconnectedAsync(exception);
    }
}