using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

/// <summary>
/// Locks in the exact yearly calculation the dashboard used before it moved to the backend:
/// delta between the first and last chart point of the year, relative to the first point.
/// </summary>
public class YearlyPerformanceTests
{
    [Fact]
    public void FromSpots_GroupsByYear_AndCalculatesDeltaNetInvestedAndPercentage()
    {
        // Arrange
        var spots = new List<ChartSpot>
        {
            Spot(new DateOnly(2024, 1, 1), 1_000m),
            Spot(new DateOnly(2024, 12, 31), 1_500m),
            Spot(new DateOnly(2025, 1, 1), 1_500m),
            Spot(new DateOnly(2025, 12, 31), 2_000m)
        };

        // Act
        var years = YearlyPerformance.FromSpots(spots);

        // Assert
        Assert.Equal(2, years.Count);

        var first = years.First();
        Assert.Equal(2024, first.Year);
        Assert.Equal(500m, first.FiatDelta);
        Assert.Equal(50d, first.PercentageChange, 3);
        Assert.Equal(1_500m, first.YearEndValue.Amount);
        Assert.Equal(1_000m, first.FiatNetInvested.Amount);

        var second = years.Last();
        Assert.Equal(2025, second.Year);
        Assert.Equal(500m, second.FiatDelta);
        Assert.Equal(33.333d, second.PercentageChange, 3);
        Assert.Equal(2_000m, second.YearEndValue.Amount);
        Assert.Equal(1_500m, second.FiatNetInvested.Amount);
    }

    [Fact]
    public void FromSpots_WhenValueFalls_ReportsANegativeDeltaAndPercentage()
    {
        // Arrange
        var spots = new List<ChartSpot>
        {
            Spot(new DateOnly(2026, 1, 1), 114_000m),
            Spot(new DateOnly(2026, 11, 29), 77_000m)
        };

        // Act
        var year = YearlyPerformance.FromSpots(spots).Single();

        // Assert
        Assert.Equal(-37_000m, year.FiatDelta);
        Assert.Equal(-32.456d, year.PercentageChange, 3);
        Assert.Equal(77_000m, year.YearEndValue.Amount);
        Assert.Equal(114_000m, year.FiatNetInvested.Amount);
    }

    [Fact]
    public void FromSpots_ReturnsEveryYearWithoutACap()
    {
        // Arrange
        var spots = Enumerable
            .Range(2018, 8)
            .Select(year => Spot(new DateOnly(year, 12, 31), year))
            .ToList();

        // Act
        var years = YearlyPerformance.FromSpots(spots);

        // Assert
        Assert.Equal(8, years.Count);
        Assert.Equal(2025, years.Last().Year);
        Assert.Equal(2018, years.First().Year);
    }

    [Fact]
    public void Constructor_WhenYearIsBeforeBitcoin_Throws()
    {
        var exception = Assert.Throws<ArgumentOutOfRangeException>(() =>
            new YearlyPerformance(
                2007,
                0m,
                0d,
                new FiatAmount(0m, FiatCurrency.UsDollar),
                new FiatAmount(0m, FiatCurrency.UsDollar)
            )
        );

        Assert.Equal("year", exception.ParamName);
    }

    [Fact]
    public void FromSpots_WhenThereIsNoHistory_ReturnsNoYears()
    {
        Assert.Empty(YearlyPerformance.FromSpots([]));
    }

    private static ChartSpot Spot(DateOnly date, decimal amount) =>
        new(date, new FiatAmount(amount, FiatCurrency.UsDollar));
}
