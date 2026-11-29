using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class SummaryReportTests
{
    [Fact]
    public void GetSummaryReport_WhenValueIsBelowNetInvested_ReportsANegativeReturn()
    {
        // Arrange: 1.26791288 BTC bought for 92,242.87 and now worth 58,717.60 per BTC.
        var portfolioId = new PortfolioId(Guid.NewGuid());
        var transaction = new Transaction(
            portfolioId,
            new TransactionId(Guid.NewGuid()),
            TransactionType.Buy,
            new FiatAmount(92_242.87m, FiatCurrency.UsDollar),
            new BitcoinAmount(1.26791288m),
            new DateTimeOffset(2025, 1, 1, 12, 0, 0, TimeSpan.Zero),
            new FiatAmount(72_750m, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(92_242.87m, FiatCurrency.UsDollar)
        );

        // Act
        var summary = new ManualTransactions([transaction]).GetSummaryReport(
            new FiatAmount(58_717.60m, FiatCurrency.UsDollar),
            FiatCurrency.UsDollar,
            Portfolio.DefaultTaxExemptionMinimumHoldingPeriod
        );

        // Assert: the return is now a signed domain amount.
        Assert.Equal(74_448.80m, summary.PortfolioValue.Amount, 2);
        Assert.Equal(-17_794.07m, summary.FiatReturnOnInvestment.Amount, 2);
        Assert.True(summary.FiatReturnOnInvestmentPercentage < 0);
        Assert.Equal(-19.29d, summary.FiatReturnOnInvestmentPercentage, 2);
    }
}
