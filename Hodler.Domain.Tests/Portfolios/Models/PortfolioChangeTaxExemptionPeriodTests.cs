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
        Assert.Equal(0m, summary.TaxFreeFiatAmount.Amount);
        Assert.Equal(0.0, summary.TaxFreeFiatAmountPercentage);
    }

    [Fact]
    public void GetSummaryReport_WithNoMinimumPeriod_TreatsAllHoldingsAsTaxFree()
    {
        // Arrange
        var manualTransactions = new ManualTransactions([CreateBuyTransaction()]);

        // Act
        var summary = manualTransactions.GetSummaryReport(
            new FiatAmount(60_000m, FiatCurrency.UsDollar),
            FiatCurrency.UsDollar,
            0
        );

        // Assert: the whole 60,000 portfolio value can be cashed out tax-free.
        Assert.Equal(60_000m, summary.TaxFreeFiatAmount.Amount);
        Assert.Equal(100d, summary.TaxFreeFiatAmountPercentage, 2);
    }

    [Fact]
    public void GetSummaryReport_WhenTaxFreeHoldingsLostValue_ReportsTheCurrentTaxFreeValue()
    {
        // Arrange: 1 BTC bought for 50,000 two years ago, now worth 40,000.
        var buy = new Transaction(
            _portfolioId,
            new TransactionId(Guid.NewGuid()),
            TransactionType.Buy,
            new FiatAmount(50_000m, FiatCurrency.UsDollar),
            new BitcoinAmount(1m),
            DateTimeOffset.UtcNow.AddYears(-2),
            new FiatAmount(50_000m, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(50_000m, FiatCurrency.UsDollar)
        );
        var manualTransactions = new ManualTransactions([buy]);

        // Act
        var summary = manualTransactions.GetSummaryReport(
            new FiatAmount(40_000m, FiatCurrency.UsDollar),
            FiatCurrency.UsDollar,
            1
        );

        // Assert: it is the current value, not a gain or a loss.
        Assert.Equal(40_000m, summary.TaxFreeFiatAmount.Amount);
        Assert.Equal(100d, summary.TaxFreeFiatAmountPercentage, 2);
    }

    [Fact]
    public void GetSummaryReport_TaxFreeAmountCannotExceedTheCurrentPortfolioValue()
    {
        // Arrange: 1 BTC bought for 50,000 two years ago, then 0.5 BTC sold.
        var buy = new Transaction(
            _portfolioId,
            new TransactionId(Guid.NewGuid()),
            TransactionType.Buy,
            new FiatAmount(50_000m, FiatCurrency.UsDollar),
            new BitcoinAmount(1m),
            DateTimeOffset.UtcNow.AddYears(-2),
            new FiatAmount(50_000m, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(50_000m, FiatCurrency.UsDollar)
        );
        var sell = new Transaction(
            _portfolioId,
            new TransactionId(Guid.NewGuid()),
            TransactionType.Sell,
            new FiatAmount(25_000m, FiatCurrency.UsDollar),
            new BitcoinAmount(0.5m),
            DateTimeOffset.UtcNow.AddMonths(-1),
            new FiatAmount(50_000m, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(25_000m, FiatCurrency.UsDollar)
        );
        var manualTransactions = new ManualTransactions([buy, sell]);

        // Act
        var summary = manualTransactions.GetSummaryReport(
            new FiatAmount(60_000m, FiatCurrency.UsDollar),
            FiatCurrency.UsDollar,
            1
        );

        // Assert: only the 0.5 BTC still held is tax-free, at its current value.
        Assert.Equal(30_000m, summary.PortfolioValue.Amount);
        Assert.Equal(30_000m, summary.TaxFreeFiatAmount.Amount);
        Assert.Equal(100d, summary.TaxFreeFiatAmountPercentage, 2);
    }

    [Fact]
    public void GetSummaryReport_OnlyCountsTheEligiblePartOfTheCurrentValue()
    {
        // Arrange: 1 BTC held for two years plus 1 BTC bought a month ago.
        var eligibleBuy = new Transaction(
            _portfolioId,
            new TransactionId(Guid.NewGuid()),
            TransactionType.Buy,
            new FiatAmount(50_000m, FiatCurrency.UsDollar),
            new BitcoinAmount(1m),
            DateTimeOffset.UtcNow.AddYears(-2),
            new FiatAmount(50_000m, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(50_000m, FiatCurrency.UsDollar)
        );
        var recentBuy = new Transaction(
            _portfolioId,
            new TransactionId(Guid.NewGuid()),
            TransactionType.Buy,
            new FiatAmount(60_000m, FiatCurrency.UsDollar),
            new BitcoinAmount(1m),
            DateTimeOffset.UtcNow.AddMonths(-1),
            new FiatAmount(60_000m, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(60_000m, FiatCurrency.UsDollar)
        );
        var manualTransactions = new ManualTransactions([eligibleBuy, recentBuy]);

        // Act
        var summary = manualTransactions.GetSummaryReport(
            new FiatAmount(60_000m, FiatCurrency.UsDollar),
            FiatCurrency.UsDollar,
            1
        );

        // Assert: only the eligible 1 BTC, worth 60,000 of the 120,000 portfolio.
        Assert.Equal(120_000m, summary.PortfolioValue.Amount);
        Assert.Equal(60_000m, summary.TaxFreeFiatAmount.Amount);
        Assert.Equal(50d, summary.TaxFreeFiatAmountPercentage, 2);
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
