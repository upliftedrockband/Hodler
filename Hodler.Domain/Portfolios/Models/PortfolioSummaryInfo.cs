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
    public FiatAmount AverageBitcoinPriceInUsd { get; }
    public FiatAmount TaxFreeFiatReturnOnInvestment { get; }
    public double TaxFreeFiatReturnOnInvestmentPercentage { get; }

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
        FiatAmount averageBitcoinPriceInUsd,
        FiatAmount taxFreeFiatReturnOnInvestment,
        double taxFreeFiatReturnOnInvestmentPercentage,
        PortfolioId? portfolioId = null
    )
    {
        FiatNetInvested = fiatNetInvested;
        TotalBitcoin = totalBitcoin;
        CurrentBitcoinPrice = currentBitcoinPrice;
        PortfolioValue = portfolioValue;
        FiatReturnOnInvestment = fiatReturnOnInvestment;
        FiatReturnOnInvestmentPercentage = fiatReturnOnInvestmentPercentage;
        AverageBitcoinPriceInUsd = averageBitcoinPriceInUsd;
        TaxFreeFiatReturnOnInvestment = taxFreeFiatReturnOnInvestment;
        TaxFreeFiatReturnOnInvestmentPercentage = taxFreeFiatReturnOnInvestmentPercentage;
        PortfolioId = portfolioId;
    }

    public static PortfolioSummaryInfo CreateEmpty(FiatCurrency currency)
    {
        var fiatAmount = FiatAmount.Zero(currency);

        return currency.IsUsDollar()
            ? Empty
            : new PortfolioSummaryInfo(
                fiatAmount,
                0,
                fiatAmount,
                fiatAmount,
                fiatAmount,
                0,
                FiatAmount.ZeroUsDollars,
                fiatAmount,
                0
            );
    }
}