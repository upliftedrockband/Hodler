using Hodler.Application.BitcoinNews.Queries.GetBitcoinNews;
using Hodler.Application.BitcoinPrices.Queries.MarketSentiment;
using Hodler.Contracts.BitcoinNews;
using Hodler.Contracts.BitcoinPrices;
using Mapster;
using MediatR;
using Microsoft.AspNetCore.Mvc;

namespace Hodler.ApiService.Market;

/// <summary>
/// Bitcoin market readings that are not tied to a portfolio position.
/// </summary>
[Route("api/[controller]")]
public class MarketController(IMediator mediator) : ApiController
{
    /// <summary>
    /// Reports the Crypto Fear &amp; Greed Index reading the instance has cached.
    /// </summary>
    /// <remarks>
    /// The score is published by alternative.me and cached until the publisher's
    /// next update; it is not measured from this instance's price history. When
    /// the index is unreachable the response is 204, so the client can say
    /// "unavailable" instead of showing a fabricated score.
    /// </remarks>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    [HttpGet("sentiment")]
    [ProducesResponseType(typeof(MarketSentimentDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> GetMarketSentimentAsync(CancellationToken cancellationToken)
    {
        var reading = await mediator.Send(new MarketSentimentQuery(), cancellationToken);

        return reading is null
            ? NoContent()
            : Ok(reading.Adapt<MarketSentimentDto>());
    }

    /// <summary>
    /// Reports the newest headlines from the Bitcoin RSS feeds the instance follows.
    /// </summary>
    /// <remarks>
    /// The feeds are merged, deduplicated and cached by a background service, so
    /// this request never waits on a publisher. An empty list means no feed could
    /// be read; the client renders an empty state rather than an error.
    /// </remarks>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    [HttpGet("news")]
    [ProducesResponseType(typeof(BitcoinNewsDto), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetBitcoinNewsAsync(CancellationToken cancellationToken)
    {
        var articles = await mediator.Send(new GetBitcoinNewsQuery(), cancellationToken);

        return Ok(
            new BitcoinNewsDto
            {
                Articles = articles.Adapt<List<BitcoinNewsArticleDto>>(),
            }
        );
    }
}
