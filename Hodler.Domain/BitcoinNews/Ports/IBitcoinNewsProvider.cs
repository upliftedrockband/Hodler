using Hodler.Domain.BitcoinNews.Models;

namespace Hodler.Domain.BitcoinNews.Ports;

/// <summary>
/// Serves the headlines from the Bitcoin feeds the instance follows.
/// Implementations cache the merged list, so a page view never waits on a
/// publisher and a sync never depends on a reader being online.
/// </summary>
public interface IBitcoinNewsProvider
{
    /// <summary>
    /// Returns the cached headlines, refreshing them when the entry has expired.
    /// Returns an empty list instead of throwing when the feeds are unreachable:
    /// an empty card is a better failure than a broken insights page.
    /// </summary>
    Task<IReadOnlyList<BitcoinNewsArticle>> GetLatestAsync(
        CancellationToken cancellationToken = default
    );

    /// <summary>
    /// Re-reads every feed and replaces the cached list. Called on a timer by the
    /// background refresh; returns the refreshed list, or an empty list when no
    /// feed could be read (the previous cache is then left untouched).
    /// </summary>
    Task<IReadOnlyList<BitcoinNewsArticle>> RefreshAsync(
        CancellationToken cancellationToken = default
    );
}
