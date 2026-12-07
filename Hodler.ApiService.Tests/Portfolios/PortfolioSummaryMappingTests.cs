using Hodler.Contracts.Portfolios.PortfolioSummary;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Shared.Models;
using Hodler.ApiService.Mappings.Portfolios;
using Mapster;

namespace Hodler.ApiService.Tests.Portfolios;

public class PortfolioSummaryMappingTests
{
    [Fact]
    public void Adapt_Loss_ExposesNegativeReturnAmountAndPercentage()
    {
        // Arrange
        // The outer map uses this config, but PortfolioSummaryMapping calls Adapt<FiatAmountDto>()
        // inside its expression, which resolves against TypeAdapterConfig.GlobalSettings. The test
        // assembly scans the mapping assemblies once in MapsterTestSetup, like the API does at startup.
        var config = new TypeAdapterConfig();
        new PortfolioSummaryMapping().Register(config);
        var summary = new PortfolioSummaryInfo(
            new FiatAmount(92_242.87m, FiatCurrency.UsDollar),
            new BitcoinAmount(1.26791288m),
            new FiatAmount(58_717.60m, FiatCurrency.UsDollar),
            new FiatAmount(74_448.80m, FiatCurrency.UsDollar),
            new FiatAmount(-17_794.07m, FiatCurrency.UsDollar),
            -19.29d,
            new FiatAmount(51_244.41m, FiatCurrency.UsDollar),
            new FiatAmount(10_000m, FiatCurrency.UsDollar),
            20d,
            new PortfolioId(Guid.NewGuid())
        );

        // Act
        var dto = summary.Adapt<PortfolioSummaryDto>(config);

        // Assert
        Assert.Equal(74_448.80m, dto.PortfolioValue.Amount, 2);
        Assert.Equal(-17_794.07m, dto.FiatReturnOnInvestment.Amount, 2);
        Assert.Equal(-19.29d, dto.FiatReturnOnInvestmentPercentage, 2);
        Assert.Equal(51_244.41m, dto.AverageBitcoinPrice.Amount, 2);
        Assert.Equal(
            Hodler.Contracts.Shared.FiatCurrency.UsDollar,
            dto.AverageBitcoinPrice.FiatCurrency
        );
        Assert.Equal(10_000m, dto.TaxFreeFiatAmount.Amount, 2);
        Assert.Equal(20d, dto.TaxFreeFiatAmountPercentage, 2);
    }
}
