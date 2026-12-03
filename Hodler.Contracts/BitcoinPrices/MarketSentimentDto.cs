namespace Hodler.Contracts.BitcoinPrices;

/// <summary>
/// Which stretch of the fear and greed scale a reading sits on. The name mirrors
/// the domain enum so clients can map it to a translated label and keep the
/// threshold decisions on the server.
/// </summary>
public enum MarketSentimentBand
{
    ExtremeFear = 0,
    Fear = 1,
    Neutral = 2,
    Greed = 3,
    ExtremeGreed = 4,
}

/// <summary>
/// The Crypto Fear &amp; Greed Index reading, published by alternative.me and
/// cached by the instance until its next update.
/// </summary>
public class MarketSentimentDto
{
    /// <summary>The score, 0 (extreme fear) to 100 (extreme greed).</summary>
    public int Value { get; set; }

    /// <summary>The band <see cref="Value"/> falls into.</summary>
    public MarketSentimentBand Band { get; set; }

    /// <summary>When the publisher measured this reading.</summary>
    public DateTimeOffset UpdatedAt { get; set; }

    /// <summary>
    /// When the publisher expects to publish the next reading, or null when it
    /// did not say.
    /// </summary>
    public DateTimeOffset? NextUpdateAt { get; set; }
}
