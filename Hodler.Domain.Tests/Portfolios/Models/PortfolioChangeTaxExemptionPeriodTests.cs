using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class PortfolioChangeTaxExemptionPeriodTests
{
    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly UserId _userId = new(Guid.NewGuid());

    [Fact]
    public void ChangeTaxExemptionMinimumHoldingPeriod_WithNewValue_UpdatesPeriod()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act
        var result = portfolio.ChangeTaxExemptionMinimumHoldingPeriod(5);

        // Assert
        Assert.True(result.IsSuccess);
        Assert.Equal(5, portfolio.TaxExemptionMinimumHoldingPeriod);
    }

    [Fact]
    public void ChangeTaxExemptionMinimumHoldingPeriod_WithZero_AllowsNoHoldingPeriod()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act
        var result = portfolio.ChangeTaxExemptionMinimumHoldingPeriod(0);

        // Assert
        Assert.True(result.IsSuccess);
        Assert.Equal(0, portfolio.TaxExemptionMinimumHoldingPeriod);
    }

    [Theory]
    [InlineData(-1)]
    [InlineData(11)]
    public void ChangeTaxExemptionMinimumHoldingPeriod_OutOfRange_ReturnsFailure(int newHoldingPeriod)
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act
        var result = portfolio.ChangeTaxExemptionMinimumHoldingPeriod(newHoldingPeriod);

        // Assert
        Assert.False(result.IsSuccess);
        Assert.Single(result.Failures);
        Assert.Contains("between 0 and 10 years", result.Failures.Single().Message);
        Assert.Equal(Portfolio.DefaultTaxExemptionMinimumHoldingPeriod, portfolio.TaxExemptionMinimumHoldingPeriod);
    }

    [Fact]
    public void ChangeTaxExemptionMinimumHoldingPeriod_WithSameValue_ReturnsSuccess()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act
        var result = portfolio.ChangeTaxExemptionMinimumHoldingPeriod(
            Portfolio.DefaultTaxExemptionMinimumHoldingPeriod
        );

        // Assert
        Assert.True(result.IsSuccess);
        Assert.Equal(
            Portfolio.DefaultTaxExemptionMinimumHoldingPeriod,
            portfolio.TaxExemptionMinimumHoldingPeriod
        );
    }

    [Fact]
    public void Constructor_WithOutOfRangePeriod_ThrowsArgumentOutOfRangeException()
    {
        // Act & Assert
        Assert.Throws<ArgumentOutOfRangeException>(() => new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            _userId,
            taxExemptionMinimumHoldingPeriod: 11
        ));
    }

    private Portfolio CreatePortfolio()
    {
        return new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            _userId
        );
    }
}
