using System.Collections.Concurrent;
using Hodler.Domain.Portfolios.Models;

namespace Hodler.ApiService.Hubs;

public interface IConnectedPortfolioTracker
{
    void Add(string connectionId, PortfolioId portfolioId);
    void Remove(string connectionId);
    IEnumerable<KeyValuePair<string, PortfolioId>> GetConnections();
}

internal sealed class ConnectedPortfolioTracker : IConnectedPortfolioTracker
{
    private readonly ConcurrentDictionary<string, PortfolioId> _connections = new();

    public void Add(string connectionId, PortfolioId portfolioId) =>
        _connections[connectionId] = portfolioId;

    public void Remove(string connectionId) =>
        _connections.TryRemove(connectionId, out _);

    public IEnumerable<KeyValuePair<string, PortfolioId>> GetConnections() =>
        _connections;
}
