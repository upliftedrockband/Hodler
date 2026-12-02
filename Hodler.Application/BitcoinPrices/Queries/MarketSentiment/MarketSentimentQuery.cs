using Hodler.Domain.BitcoinPrices.Models;
using MediatR;

namespace Hodler.Application.BitcoinPrices.Queries.MarketSentiment;

/// <summary>
/// Asks for the latest fear and greed reading. The index is global, so there is
/// no currency or portfolio to narrow it down.
/// </summary>
public class MarketSentimentQuery : IRequest<MarketSentimentReading?>
{
}
