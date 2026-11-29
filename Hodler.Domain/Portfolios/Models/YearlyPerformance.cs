using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models;

/// <summary>
/// One year of portfolio performance, calculated by the backend so clients only have to render it.
/// The math is the same one the dashboard used to run locally: the delta is the change between the
/// first and the last chart point of the year.
/// </summary>
public sealed record YearlyPerformance
{
    /// <summary>The first year in which Bitcoin existed and a portfolio can have activity.</summary>
    public const int FirstBitcoinYear = 2008;

    /// <summary>The calendar year.</summary>
    public int Year { get; }

    /// <summary>
    /// Signed change from the first to the last chart point of the year. Negative means the portfolio
    /// value fell.
    /// </summary>
    public decimal FiatDelta { get; }

    /// <summary>
    /// <see cref="FiatDelta"/> relative to the value at the first chart point of the year.
    /// </summary>
    public double PercentageChange { get; }

    /// <summary>Portfolio value at the last chart point of the year.</summary>
    public FiatAmount YearEndValue { get; }

    /// <summary>
    /// The net invested amount shown on the year detail page: the year-end value minus the delta,
    /// which is the value at the first chart point of the year.
    /// </summary>
    public FiatAmount FiatNetInvested { get; }

    public YearlyPerformance(
        int year,
        decimal fiatDelta,
        double percentageChange,
        FiatAmount yearEndValue,
        FiatAmount fiatNetInvested
    )
    {
        if (year < FirstBitcoinYear)
            throw new ArgumentOutOfRangeException(
                nameof(year),
                year,
                $"Yearly performance cannot start before {FirstBitcoinYear}, the first Bitcoin year."
            );

        Year = year;
        FiatDelta = fiatDelta;
        PercentageChange = percentageChange;
        YearEndValue = yearEndValue;
        FiatNetInvested = fiatNetInvested;
    }

    /// <summary>
    /// Builds the yearly performance series from the portfolio value chart, preserving the exact
    /// calculation the client used before it moved to the backend.
    /// </summary>
    public static IReadOnlyCollection<YearlyPerformance> FromSpots(
        IReadOnlyCollection<ChartSpot> spots
    )
    {
        ArgumentNullException.ThrowIfNull(spots);

        var years = new List<YearlyPerformance>();
        var sorted = spots.OrderBy(spot => spot.Date).ToList();

        for (var index = 0; index < sorted.Count;)
        {
            var year = sorted[index].Date.Year;
            var start = sorted[index].PortfolioValue;
            var end = start;

            while (index < sorted.Count && sorted[index].Date.Year == year)
            {
                end = sorted[index].PortfolioValue;
                index++;
            }

            var delta = end.Amount - start.Amount;
            var percentageChange = start.Amount > 0
                ? Convert.ToDouble(delta / start.Amount * 100)
                : 0d;

            years.Add(
                new YearlyPerformance(
                    year,
                    delta,
                    percentageChange,
                    end,
                    start
                )
            );
        }

        return years;
    }
}
