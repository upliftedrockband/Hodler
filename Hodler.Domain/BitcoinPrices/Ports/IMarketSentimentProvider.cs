using Hodler.Domain.BitcoinPrices.Models;

namespace Hodler.Domain.BitcoinPrices.Ports;

/// <summary>
/// Publishes the market's fear and greed reading. The score is measured by a
/// third-party index rather than by Hodler, so implementations are expected to
/// cache it until the publisher announces the next update.
/// </summary>
public interface IMarketSentimentProvider
{
    /// <summary>
    /// Returns the latest reading, or <c>null</c> when the index is unreachable
    /// and no reading is cached. An unavailable index is not an error: callers
    /// render "unavailable" instead of a fabricated score.
    /// </summary>
    Task<MarketSentimentReading?> GetLatestAsync(CancellationToken cancellationToken = default);
}
