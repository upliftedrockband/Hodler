using Hodler.Application.Shared.Queries;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.BitcoinPrices.Queries.MarketSentiment;

/// <summary>
/// Reads the market's fear and greed reading from the provider, which caches the
/// published index until its next update. Hodler does not measure the score.
/// </summary>
public class MarketSentimentQueryHandler(
    IMarketSentimentProvider provider,
    ILogger<MarketSentimentQueryHandler> logger
) : QueryHandler<MarketSentimentQuery, MarketSentimentReading?>(logger)
{
    protected override Task<MarketSentimentReading?> HandleQueryAsync(
        MarketSentimentQuery request,
        CancellationToken cancellationToken
    ) => provider.GetLatestAsync(cancellationToken);
}
