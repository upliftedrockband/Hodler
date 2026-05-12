namespace Hodler.Contracts.Users;

public class AccountSettingsContract
{
    public string Theme { get; set; } = null!;
    public FiatCurrencyContract DisplayCurrency { get; set; } = null!;
    public int PortfolioTaxExemptionMinimumHoldingPeriod { get; set; }
}