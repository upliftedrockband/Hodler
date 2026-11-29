using Hodler.Contracts.Portfolios.PortfolioValueChart;
using Hodler.Domain.Portfolios.Models;
using Mapster;

namespace Hodler.ApiService.Mappings.Portfolios;

public class ChartCandleMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config
            .NewConfig<ChartSpot, ChartSpotDto>()
            .Map(x => x.Date, x => x.Date)
            .Map(x => x.PortfolioValue, x => x.PortfolioValue);

        config
            .NewConfig<YearlyPerformance, YearlyPerformanceDto>();

        config
            .NewConfig<PortfolioValueChartInfo, PortfolioValueChartDto>()
            .Map(dest => dest.Spots, src => src.Spots)
            .Map(dest => dest.PortfolioValueInFiat, src => src.PortfolioValueInFiat)
            .Map(dest => dest.FiatReturnOnInvestmentPercentage, src => src.FiatReturnOnInvestmentPercentage)
            .Map(dest => dest.YearlyPerformance, src => src.YearlyPerformance);
    }
}