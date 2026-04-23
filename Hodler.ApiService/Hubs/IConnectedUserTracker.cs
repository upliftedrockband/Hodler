using System.Collections.Concurrent;

namespace Hodler.ApiService.Hubs;

public interface IConnectedUserTracker
{
    void Add(string userId);
    void Remove(string userId);
    IEnumerable<string> GetConnectedUserIds();
}

internal sealed class ConnectedUserTracker : IConnectedUserTracker
{
    private readonly ConcurrentDictionary<string, byte> _connectedUsers = new();

    public void Add(string userId) => _connectedUsers.TryAdd(userId, 0);

    public void Remove(string userId) => _connectedUsers.TryRemove(userId, out _);

    public IEnumerable<string> GetConnectedUserIds() => _connectedUsers.Keys;
}
