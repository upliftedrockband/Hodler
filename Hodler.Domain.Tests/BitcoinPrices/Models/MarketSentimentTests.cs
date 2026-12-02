using Hodler.Domain.BitcoinPrices.Models;

namespace Hodler.Domain.Tests.BitcoinPrices.Models;

/// <summary>
/// The index itself is published by alternative.me; what must not drift here is
/// how this instance labels a published score.
/// </summary>
public class MarketSentimentTests
{
    [Fact]
    public void BandFor_UsesTheClassicCuts()
    {
        Assert.Equal(MarketSentimentBand.ExtremeFear, MarketSentimentReading.BandFor(0));
        Assert.Equal(MarketSentimentBand.ExtremeFear, MarketSentimentReading.BandFor(24));
        Assert.Equal(MarketSentimentBand.Fear, MarketSentimentReading.BandFor(25));
        Assert.Equal(MarketSentimentBand.Fear, MarketSentimentReading.BandFor(44));
        Assert.Equal(MarketSentimentBand.Neutral, MarketSentimentReading.BandFor(45));
        Assert.Equal(MarketSentimentBand.Neutral, MarketSentimentReading.BandFor(55));
        Assert.Equal(MarketSentimentBand.Greed, MarketSentimentReading.BandFor(56));
        Assert.Equal(MarketSentimentBand.Greed, MarketSentimentReading.BandFor(75));
        Assert.Equal(MarketSentimentBand.ExtremeGreed, MarketSentimentReading.BandFor(76));
        Assert.Equal(MarketSentimentBand.ExtremeGreed, MarketSentimentReading.BandFor(100));
    }

    [Fact]
    public void FromReading_CarriesTheScoreBandAndUpdateWindow()
    {
        var updatedAt = new DateTimeOffset(2026, 12, 2, 0, 0, 0, TimeSpan.Zero);
        var nextUpdateAt = updatedAt.AddHours(12);

        var reading = MarketSentimentReading.FromReading(12, updatedAt, nextUpdateAt);

        Assert.Equal(12, reading.Value);
        Assert.Equal(MarketSentimentBand.ExtremeFear, reading.Band);
        Assert.Equal(updatedAt, reading.UpdatedAt);
        Assert.Equal(nextUpdateAt, reading.NextUpdateAt);
    }

    [Theory]
    [InlineData(-1)]
    [InlineData(101)]
    public void FromReading_RejectsScoresOutsideTheScale(int value)
    {
        Assert.Throws<ArgumentOutOfRangeException>(() =>
            MarketSentimentReading.FromReading(value, DateTimeOffset.UtcNow)
        );
    }
}
