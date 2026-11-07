using Hodler.Domain.Portfolios.Models;

namespace Hodler.Domain.Portfolios.Services;

/// <summary>
/// Pushes portfolio summaries to the clients currently subscribed to real-time updates, so a
/// background recalculation becomes visible without the client polling.
/// </summary>
public interface IPortfolioSummaryBroadcaster
{
    Task BroadcastToAllConnectionsAsync(CancellationToken cancellationToken = default);

    Task PushPortfolioSummaryAsync(
        PortfolioId portfolioId,
        CancellationToken cancellationToken = default
    );
}
