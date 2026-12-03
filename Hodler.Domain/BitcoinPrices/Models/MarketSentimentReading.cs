namespace Hodler.Domain.BitcoinPrices.Models;

/// <summary>
/// Which stretch of the fear and greed scale a reading sits on.
/// </summary>
public enum MarketSentimentBand
{
    /// <summary>0-24: the market is pricing in a lot of bad news.</summary>
    ExtremeFear = 0,

    /// <summary>25-44: cautious, but not panicking.</summary>
    Fear = 1,

    /// <summary>45-55: no clear lean either way.</summary>
    Neutral = 2,

    /// <summary>56-75: buyers are leaning in.</summary>
    Greed = 3,

    /// <summary>76-100: the market is stretched to the greedy side.</summary>
    ExtremeGreed = 4,
}

/// <summary>
/// One Crypto Fear &amp; Greed Index reading: a 0-100 score for how heated or
/// fearful the bitcoin market is right now.
///
/// Hodler does not derive the score itself. The reading is published by
/// alternative.me, which publishes a new value once a day, and this model only
/// carries it plus the band its score falls into. The band cuts live here so
/// every client labels a score the same way, and <see cref="NextUpdateAt"/> lets
/// the cache expire at the moment the publisher says the next value is due
/// instead of polling on a fixed timer.
/// </summary>
public sealed class MarketSentimentReading
{
    /// <summary>Top of the extreme-fear band (0-24).</summary>
    public const int ExtremeFearCeiling = 24;

    /// <summary>Top of the fear band (25-44).</summary>
    public const int FearCeiling = 44;

    /// <summary>Top of the neutral band (45-55).</summary>
    public const int NeutralCeiling = 55;

    /// <summary>Top of the greed band (56-75); above it is extreme greed.</summary>
    public const int GreedCeiling = 75;

    /// <summary>The score, 0 (extreme fear) to 100 (extreme greed).</summary>
    public int Value { get; }

    /// <summary>The band <see cref="Value"/> falls into.</summary>
    public MarketSentimentBand Band { get; }

    /// <summary>When the publisher measured this reading.</summary>
    public DateTimeOffset UpdatedAt { get; }

    /// <summary>
    /// When the publisher expects to publish the next reading, or <c>null</c>
    /// when it did not say.
    /// </summary>
    public DateTimeOffset? NextUpdateAt { get; }

    private MarketSentimentReading(int value, DateTimeOffset updatedAt, DateTimeOffset? nextUpdateAt)
    {
        Value = value;
        Band = BandFor(value);
        UpdatedAt = updatedAt;
        NextUpdateAt = nextUpdateAt;
    }

    /// <summary>
    /// Builds a reading from the published score. Scores outside 0-100 are a
    /// broken feed rather than a market mood, so they are rejected.
    /// </summary>
    public static MarketSentimentReading FromReading(
        int value,
        DateTimeOffset updatedAt,
        DateTimeOffset? nextUpdateAt = null
    )
    {
        ArgumentOutOfRangeException.ThrowIfNegative(value);
        ArgumentOutOfRangeException.ThrowIfGreaterThan(value, 100);

        return new MarketSentimentReading(value, updatedAt, nextUpdateAt);
    }

    /// <summary>The band a score falls into, using the classic crypto index cuts.</summary>
    public static MarketSentimentBand BandFor(int value) => value switch
    {
        <= ExtremeFearCeiling => MarketSentimentBand.ExtremeFear,
        <= FearCeiling => MarketSentimentBand.Fear,
        <= NeutralCeiling => MarketSentimentBand.Neutral,
        <= GreedCeiling => MarketSentimentBand.Greed,
        _ => MarketSentimentBand.ExtremeGreed,
    };
}
