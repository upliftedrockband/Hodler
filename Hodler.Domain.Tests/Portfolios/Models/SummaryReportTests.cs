using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class SummaryReportTests
{
    private static readonly DateTimeOffset FirstOfJanuary = new(2025, 1, 1, 12, 0, 0, TimeSpan.Zero);
    private static readonly DateTimeOffset FirstOfFebruary = new(2025, 2, 1, 12, 0, 0, TimeSpan.Zero);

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

    [Fact]
    public void GetSummaryReport_AverageCostIsWeightedByBitcoinAmount()
    {
        // Arrange: 0.9 BTC at 20k market price and 0.1 BTC at 90k. The unweighted mean of
        // the daily market prices is 55,000; the money actually paid per BTC is 27,000.
        var portfolioId = new PortfolioId(Guid.NewGuid());
        var cheap = CreateTransaction(portfolioId, TransactionType.Buy, 18_000m, 0.9m, 20_000m, FirstOfJanuary);
        var expensive = CreateTransaction(portfolioId, TransactionType.Buy, 9_000m, 0.1m, 90_000m, FirstOfFebruary);

        // Act
        var summary = new ManualTransactions([cheap, expensive]).GetSummaryReport(
            new FiatAmount(30_000m, FiatCurrency.UsDollar),
            FiatCurrency.UsDollar,
            Portfolio.DefaultTaxExemptionMinimumHoldingPeriod
        );

        // Assert
        Assert.Equal(1m, summary.TotalBitcoin.Amount);
        Assert.Equal(27_000m, summary.AverageCostInDisplayCurrency.Amount, 2);
        Assert.Equal(FiatCurrency.UsDollar.Id, summary.AverageCostInDisplayCurrency.FiatCurrency.Id);

        // The tile is the break-even price, so it must agree with the signed P/L.
        Assert.Equal(
            summary.FiatReturnOnInvestment.Amount,
            (30_000m - summary.AverageCostInDisplayCurrency.Amount) * summary.TotalBitcoin.Amount,
            2
        );
    }

    [Fact]
    public void GetSummaryReport_AverageCostAfterSell_IsTheBreakEvenPrice()
    {
        // Arrange: buy 1 BTC for 60,000, then sell 0.25 BTC for 10,000.
        // Net invested is 50,000 for the 0.75 BTC still held, so break-even is 66,666.67.
        var portfolioId = new PortfolioId(Guid.NewGuid());
        var buy = CreateTransaction(portfolioId, TransactionType.Buy, 60_000m, 1m, 60_000m, FirstOfJanuary);
        var sell = CreateTransaction(portfolioId, TransactionType.Sell, 10_000m, 0.25m, 40_000m, FirstOfFebruary);

        // Act
        var summary = new ManualTransactions([buy, sell]).GetSummaryReport(
            new FiatAmount(60_000m, FiatCurrency.UsDollar),
            FiatCurrency.UsDollar,
            Portfolio.DefaultTaxExemptionMinimumHoldingPeriod
        );

        // Assert
        Assert.Equal(0.75m, summary.TotalBitcoin.Amount);
        Assert.Equal(50_000m, summary.FiatNetInvested.Amount);
        Assert.Equal(66_666.67m, summary.AverageCostInDisplayCurrency.Amount, 2);
        Assert.Equal(-5_000m, summary.FiatReturnOnInvestment.Amount, 2);
    }

    [Fact]
    public void GetSummaryReport_WhenNothingIsHeld_ReportsAZeroAverageCost()
    {
        // Arrange: buy and then sell the whole position.
        var portfolioId = new PortfolioId(Guid.NewGuid());
        var buy = CreateTransaction(portfolioId, TransactionType.Buy, 10_000m, 0.5m, 20_000m, FirstOfJanuary);
        var sell = CreateTransaction(portfolioId, TransactionType.Sell, 12_000m, 0.5m, 24_000m, FirstOfFebruary);

        // Act
        var summary = new ManualTransactions([buy, sell]).GetSummaryReport(
            new FiatAmount(30_000m, FiatCurrency.UsDollar),
            FiatCurrency.UsDollar,
            Portfolio.DefaultTaxExemptionMinimumHoldingPeriod
        );

        // Assert
        Assert.Equal(0m, summary.TotalBitcoin.Amount);
        Assert.Equal(0m, summary.AverageCostInDisplayCurrency.Amount);
        Assert.Equal(FiatCurrency.UsDollar.Id, summary.AverageCostInDisplayCurrency.FiatCurrency.Id);
    }

    [Fact]
    public void GetSummaryReport_AverageCostIsDenominatedInTheDisplayCurrency()
    {
        // Arrange: a euro portfolio. The stored USD market price must not leak into the
        // average cost, which is the euro amount actually paid divided by BTC.
        var portfolioId = new PortfolioId(Guid.NewGuid());
        var buy = new Transaction(
            portfolioId,
            new TransactionId(Guid.NewGuid()),
            TransactionType.Buy,
            new FiatAmount(11_000m, FiatCurrency.UsDollar),
            new BitcoinAmount(0.5m),
            FirstOfJanuary,
            new FiatAmount(22_000m, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(10_000m, FiatCurrency.Euro)
        );

        // Act
        var summary = new ManualTransactions([buy]).GetSummaryReport(
            new FiatAmount(25_000m, FiatCurrency.Euro),
            FiatCurrency.Euro,
            Portfolio.DefaultTaxExemptionMinimumHoldingPeriod
        );

        // Assert
        Assert.Equal(20_000m, summary.AverageCostInDisplayCurrency.Amount, 2);
        Assert.Equal(FiatCurrency.Euro.Id, summary.AverageCostInDisplayCurrency.FiatCurrency.Id);
    }

    private static Transaction CreateTransaction(
        PortfolioId portfolioId,
        TransactionType type,
        decimal fiatAmount,
        decimal btcAmount,
        decimal marketPrice,
        DateTimeOffset timestamp
    ) =>
        new(
            portfolioId,
            new TransactionId(Guid.NewGuid()),
            type,
            new FiatAmount(fiatAmount, FiatCurrency.UsDollar),
            new BitcoinAmount(btcAmount),
            timestamp,
            new FiatAmount(marketPrice, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(fiatAmount, FiatCurrency.UsDollar)
        );
}

public class EmptyPortfolioSummaryTests
{
    private sealed class FixedPriceProvider(FiatAmount price) : Hodler.Domain.BitcoinPrices.Ports.ICurrentBitcoinPriceProvider
    {
        public Task<FiatAmount> GetCurrentBitcoinPriceInAmericanDollarsAsync(CancellationToken cancellationToken = default) =>
            Task.FromResult(price);

        public Task<Hodler.Domain.BitcoinPrices.Models.IFiatAmountCatalog> GetBitcoinPriceCatalogAsync(CancellationToken cancellationToken = default) =>
            throw new NotSupportedException();

        public Task<FiatAmount> GetCurrentBitcoinPriceAsync(FiatCurrency displayCurrency, CancellationToken cancellationToken = default) =>
            Task.FromResult(price);
    }

    [Fact]
    public async Task EmptyPortfolio_StillReportsTheLiveBitcoinPrice()
    {
        var livePrice = new FiatAmount(91_234.50m, FiatCurrency.Euro);

        var summary = await new ManualTransactions([]).GetSummaryReportAsync(
            new FixedPriceProvider(livePrice),
            FiatCurrency.Euro,
            Portfolio.DefaultTaxExemptionMinimumHoldingPeriod,
            CancellationToken.None
        );

        Assert.Equal(91_234.50m, summary.CurrentBitcoinPrice.Amount);
        Assert.Equal(FiatCurrency.Euro, summary.CurrentBitcoinPrice.FiatCurrency);
        Assert.Equal(0m, summary.PortfolioValue.Amount);
        Assert.Equal(0m, summary.FiatNetInvested.Amount);
        Assert.Equal(0d, summary.FiatReturnOnInvestmentPercentage);
    }

    [Fact]
    public void EmptyPortfolio_WithKnownPrice_KeepsItInTheSyncOverload()
    {
        var livePrice = new FiatAmount(60_000m, FiatCurrency.UsDollar);

        var summary = new ManualTransactions([]).GetSummaryReport(
            livePrice,
            FiatCurrency.UsDollar,
            Portfolio.DefaultTaxExemptionMinimumHoldingPeriod
        );

        Assert.Equal(60_000m, summary.CurrentBitcoinPrice.Amount);
        Assert.Equal(0m, summary.PortfolioValue.Amount);
    }
}
