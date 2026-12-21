using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models;

public sealed class PortfolioSummaryInfo
{
    public PortfolioId? PortfolioId { get; }
    public FiatAmount FiatNetInvested { get; }
    public BitcoinAmount TotalBitcoin { get; }
    public FiatAmount CurrentBitcoinPrice { get; }
    public FiatAmount PortfolioValue { get; }
    public FiatAmount FiatReturnOnInvestment { get; }
    public double FiatReturnOnInvestmentPercentage { get; }
    public FiatAmount AverageCostInDisplayCurrency { get; }
    public FiatAmount TaxFreeFiatAmount { get; }
    public double TaxFreeFiatAmountPercentage { get; }

    public static PortfolioSummaryInfo Empty =>
        new(
            FiatAmount.ZeroUsDollars,
            0,
            FiatAmount.ZeroUsDollars,
            FiatAmount.ZeroUsDollars,
            FiatAmount.ZeroUsDollars,
            0,
            FiatAmount.ZeroUsDollars,
            FiatAmount.ZeroUsDollars,
            0
        );

    public PortfolioSummaryInfo(
        FiatAmount fiatNetInvested,
        BitcoinAmount totalBitcoin,
        FiatAmount currentBitcoinPrice,
        FiatAmount portfolioValue,
        FiatAmount fiatReturnOnInvestment,
        double fiatReturnOnInvestmentPercentage,
        FiatAmount averageCostInDisplayCurrency,
        FiatAmount taxFreeFiatAmount,
        double taxFreeFiatAmountPercentage,
        PortfolioId? portfolioId = null
    )
    {
        FiatNetInvested = fiatNetInvested;
        TotalBitcoin = totalBitcoin;
        CurrentBitcoinPrice = currentBitcoinPrice;
        PortfolioValue = portfolioValue;
        FiatReturnOnInvestment = fiatReturnOnInvestment;
        FiatReturnOnInvestmentPercentage = fiatReturnOnInvestmentPercentage;
        AverageCostInDisplayCurrency = averageCostInDisplayCurrency;
        TaxFreeFiatAmount = taxFreeFiatAmount;
        TaxFreeFiatAmountPercentage = taxFreeFiatAmountPercentage;
        PortfolioId = portfolioId;
    }

    /// <summary>
    /// Summary of an account that has no transactions yet. The live bitcoin price is still
    /// reported so the dashboard and insights show today's price instead of zero; everything
    /// that describes the (empty) holdings stays zero.
    /// </summary>
    public static PortfolioSummaryInfo CreateEmpty(FiatCurrency currency, FiatAmount? currentBitcoinPrice = null)
    {
        var fiatAmount = FiatAmount.Zero(currency);

        return new PortfolioSummaryInfo(
            fiatAmount,
            0,
            currentBitcoinPrice ?? fiatAmount,
            fiatAmount,
            fiatAmount,
            0,
            fiatAmount,
            fiatAmount,
            0
        );
    }
}