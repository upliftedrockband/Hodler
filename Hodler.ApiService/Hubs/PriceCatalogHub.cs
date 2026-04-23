using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace Hodler.ApiService.Hubs;

[Authorize]
public class PriceCatalogHub : Hub
{
    private readonly IConnectedUserTracker _connectedUserTracker;

    public PriceCatalogHub(IConnectedUserTracker connectedUserTracker)
    {
        _connectedUserTracker = connectedUserTracker;
    }

    public override Task OnConnectedAsync()
    {
        var userId = Context.UserIdentifier;
        if (userId is not null)
            _connectedUserTracker.Add(userId);

        return base.OnConnectedAsync();
    }

    public override Task OnDisconnectedAsync(Exception? exception)
    {
        var userId = Context.UserIdentifier;
        if (userId is not null)
            _connectedUserTracker.Remove(userId);

        return base.OnDisconnectedAsync(exception);
    }
}