using System.Globalization;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.Repositories.BitcoinPrices.Seed;

namespace Hodler.ApiService.Tests.BitcoinPrices;

public class BitcoinPriceSeedTests
{
    [Fact]
    public async Task EmbeddedSeed_ParsesAndCoversEverySupportedCurrencyWithoutGaps()
    {
        // Arrange
        await using var stream = typeof(BitcoinPriceSeedImporter)
            .Assembly
            .GetManifestResourceStream(BitcoinPriceSeedImporter.ResourceName);

        Assert.NotNull(stream);

        // Act
        var points = await BitcoinPriceCsv.ReadCompressedAsync(stream);

        // Assert
        Assert.NotEmpty(points);
        Assert.Equal(
            IFiatAmountCatalog.SupportedFiatCurrencies.Count,
            points.Select(point => point.Currency).Distinct().Count()
        );

        var first = points.Min(point => point.Date);
        var last = points.Max(point => point.Date);

        // The first free BTC market price is from 2010; Bitcoin did not trade before that.
        Assert.True(first.Year is 2010, $"The seed unexpectedly starts at {first}.");
        Assert.True(last >= new DateOnly(2026, 11, 28), $"The seed ends at {last}.");

        foreach (var currency in points.GroupBy(point => point.Currency))
        {
            var dates = currency.Select(point => point.Date).ToHashSet();
            var currencyFirst = dates.Min();
            var currencyLast = dates.Max();
            var expected = currencyLast.DayNumber - currencyFirst.DayNumber + 1;

            Assert.Equal(expected, dates.Count);
            Assert.All(currency, point => Assert.True(point.Close > 0));
        }

        // Every currency shares the same range, so the chart can compare them.
        Assert.Single(points.GroupBy(point => point.Currency).Select(group => group.Count()).Distinct());
    }

    [Fact]
    public async Task CompressedCsv_RoundTrips()
    {
        // Arrange
        var expected = new List<BitcoinPriceSeedPoint>
        {
            new(new DateOnly(2010, 8, 18), FiatCurrency.UsDollar.Id, 0.07m),
            new(new DateOnly(2026, 11, 27), FiatCurrency.Euro.Id, 54_271.12m),
            new(new DateOnly(2026, 11, 28), FiatCurrency.TurkishLira.Id, 3_020_046.723088m)
        };

        // Act
        await using var stream = new MemoryStream();
        await BitcoinPriceCsv.WriteCompressedAsync(stream, expected);
        stream.Position = 0;
        var actual = await BitcoinPriceCsv.ReadCompressedAsync(stream);

        // Assert
        Assert.Equal(expected.Count, actual.Count);

        foreach (var point in expected)
            Assert.Contains(point, actual);
    }

    [Theory]
    [InlineData("2024-01-02,USD,123.45", 2, "123.45")]
    [InlineData("2010-08-18,EUR,0.054348", 1, "0.054348")]
    public void ParseLine_WithValidColumns_ReturnsThePoint(
        string line,
        int expectedCurrency,
        string expectedClose
    )
    {
        // Act
        var point = BitcoinPriceCsv.ParseLine(line);

        // Assert
        Assert.Equal(expectedCurrency, point.Currency);
        Assert.Equal(decimal.Parse(expectedClose, CultureInfo.InvariantCulture), point.Close);
    }

    [Theory]
    [InlineData("2024-01-02,USD")]
    [InlineData("2024-01-02,XYZ,10")]
    [InlineData("02/01/2024,USD,10")]
    [InlineData("2024-01-02,USD,-1")]
    [InlineData("2024-01-02,USD,0")]
    public void ParseLine_WithInvalidColumns_Throws(string line)
    {
        Assert.Throws<FormatException>(() => BitcoinPriceCsv.ParseLine(line));
    }
}
