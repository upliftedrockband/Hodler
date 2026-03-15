namespace Hodler.Contracts.Users;

public class AccountSettingsContract
{
    public string Theme { get; set; }
    public FiatCurrencyContract DisplayCurrency { get; set; }
    public int PortfolioTaxExemptionMinimumHoldingPeriod { get; set; }
}