using Hodler.Contracts.Shared;

namespace Hodler.Contracts.Portfolios.PortfolioValueChart;

public class PortfolioValueChartDto
{
    public IReadOnlyCollection<ChartSpotDto> Spots { get; set; } = null!;
    public FiatAmountDto PortfolioValueInFiat { get; set; } = null!;
    public double FiatReturnOnInvestmentPercentage { get; set; }
    public IReadOnlyCollection<YearlyPerformanceDto> YearlyPerformance { get; set; } = [];
}