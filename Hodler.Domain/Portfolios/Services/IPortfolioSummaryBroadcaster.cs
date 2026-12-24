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

    /// <summary>
    /// Notifies the clients tracking a portfolio that its wallet list changed (a wallet was
    /// imported or its transactions were re-valued), so they can reload it without waiting for
    /// the next periodic summary push.
    /// </summary>
    Task PushWalletsUpdatedAsync(
        PortfolioId portfolioId,
        CancellationToken cancellationToken = default
    );

    /// <summary>
    /// Notifies clients tracking a portfolio that a synced wallet which counts as investments
    /// changed, so they reload the value chart and its yearly performance.
    /// </summary>
    Task PushPortfolioChartUpdatedAsync(
        PortfolioId portfolioId,
        CancellationToken cancellationToken = default
    );
}
