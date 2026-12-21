using Hodler.Application.BitcoinNews.Queries.GetBitcoinNews;
using Hodler.Application.BitcoinPrices.Queries.CurrentBitcoinPrice;
using Hodler.Application.BitcoinPrices.Queries.MarketSentiment;
using Hodler.Contracts.BitcoinNews;
using Hodler.Contracts.BitcoinPrices;
using Hodler.Contracts.Users.Admin;
using Mapster;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using ContractFiatCurrency = Hodler.Contracts.Shared.FiatCurrency;
using FiatAmountDto = Hodler.Contracts.Shared.FiatAmountDto;

namespace Hodler.ApiService.Market;

/// <summary>
/// Bitcoin market readings that are not tied to a portfolio position.
/// </summary>
[Route("api/[controller]")]
public class MarketController(IMediator mediator) : ApiController
{
    /// <summary>
    /// Reports the current market price of one bitcoin in the requested currency.
    /// </summary>
    /// <remarks>
    /// Anonymous on purpose: the signed-out landing page prices its fiat donation
    /// presets with it and has no session to authenticate with. The reading is
    /// public market data, and the ticker behind it is cached for 20 seconds, so
    /// the route cannot amplify traffic to the price publisher.
    /// </remarks>
    /// <param name="currency">The fiat currency the price should be expressed in.</param>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    [HttpGet("bitcoinPrice")]
    [AllowAnonymous]
    [EnableRateLimiting(ServiceConstants.RateLimitMarketPrice)]
    [ProducesResponseType(typeof(FiatAmountDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> GetCurrentBitcoinPriceAsync(
        [FromQuery] ContractFiatCurrency currency,
        CancellationToken cancellationToken
    )
    {
        if (!Enum.IsDefined(currency))
            return BadRequest("Unsupported fiat currency.");

        var price = await mediator.Send(
            new CurrentBitcoinPriceQuery(
                Domain.Shared.Models.FiatCurrency.GetById((int)currency)
            ),
            cancellationToken
        );

        return Ok(price.Adapt<FiatAmountDto>());
    }

    /// <summary>
    /// Reports whether the optional third-party market feeds (news headlines and the fear and
    /// greed index) are enabled, so the client can hide those cards when an administrator turned
    /// them off. Anonymous: it reveals nothing beyond a boolean.
    /// </summary>
    [HttpGet("feeds")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(MarketFeedsDto), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetMarketFeedsAsync(CancellationToken cancellationToken)
    {
        var enabled = await mediator.Send(
            new Application.Users.Queries.Admin.GetMarketFeedsQuery(),
            cancellationToken
        );

        return Ok(new MarketFeedsDto { Enabled = enabled });
    }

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
