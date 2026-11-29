using Hodler.Contracts.Shared;

namespace Hodler.Contracts.Portfolios.PortfolioValueChart;

/// <summary>
/// Backend-calculated performance for one calendar year.
/// <see cref="FiatDelta"/> is signed, so losses are negative.
/// </summary>
public record YearlyPerformanceDto(
    int Year,
    decimal FiatDelta,
    double PercentageChange,
    FiatAmountDto YearEndValue,
    FiatAmountDto FiatNetInvested
);
