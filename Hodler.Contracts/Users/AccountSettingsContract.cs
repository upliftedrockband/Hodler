namespace Hodler.Contracts.Users;

public class AccountSettingsContract
{
    public string Theme { get; set; } = "";
    public FiatCurrencyContract? DisplayCurrency { get; set; }
    public int PortfolioTaxExemptionMinimumHoldingPeriod { get; set; }
    public string Email { get; set; } = "";
    public string DisplayName { get; set; } = "";
    public string? AvatarBase64 { get; set; }
    public string? AvatarContentType { get; set; }
    public string Language { get; set; } = "en";
}