using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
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
    [InlineData(-2)]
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

    [Fact]
    public void ChangeTaxExemptionMinimumHoldingPeriod_WithAlwaysTaxable_IsAllowed()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act
        var result = portfolio.ChangeTaxExemptionMinimumHoldingPeriod(Portfolio.AlwaysTaxableHoldingPeriod);

        // Assert
        Assert.True(result.IsSuccess);
        Assert.Equal(Portfolio.AlwaysTaxableHoldingPeriod, portfolio.TaxExemptionMinimumHoldingPeriod);
    }

    [Fact]
    public void GetSummaryReport_WithAlwaysTaxablePeriod_ReturnsZeroTaxFreeAmount()
    {
        // Arrange
        var manualTransactions = new ManualTransactions([CreateBuyTransaction()]);

        // Act
        var summary = manualTransactions.GetSummaryReport(
            new FiatAmount(60_000m, FiatCurrency.UsDollar),
            FiatCurrency.UsDollar,
            Portfolio.AlwaysTaxableHoldingPeriod
        );

        // Assert
        Assert.Equal(0m, summary.TaxFreeFiatReturnOnInvestment.Amount);
        Assert.Equal(0.0, summary.TaxFreeFiatReturnOnInvestmentPercentage);
    }

    [Fact]
    public void GetSummaryReport_WithNoMinimumPeriod_TreatsAllGainsAsTaxFree()
    {
        // Arrange
        var manualTransactions = new ManualTransactions([CreateBuyTransaction()]);

        // Act
        var summary = manualTransactions.GetSummaryReport(
            new FiatAmount(60_000m, FiatCurrency.UsDollar),
            FiatCurrency.UsDollar,
            0
        );

        // Assert
        Assert.Equal(60_000m, summary.TaxFreeFiatReturnOnInvestment.Amount);
    }

    private Transaction CreateBuyTransaction()
    {
        return new Transaction(
            _portfolioId,
            new TransactionId(Guid.NewGuid()),
            TransactionType.Buy,
            new FiatAmount(1_000m, FiatCurrency.UsDollar),
            new BitcoinAmount(1m),
            DateTimeOffset.UtcNow.AddMonths(-6),
            new FiatAmount(50_000m, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(1_000m, FiatCurrency.UsDollar)
        );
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
