using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Shared.Models;

public class AppConfiguration : UserSettings
{
    public FiatCurrency DisplayCurrency { get; }
    public int PortfolioTaxExemptionMinimumHoldingPeriodInYears { get; }
    public string Email { get; }
    public string DisplayNameValue { get; }

    public AppConfiguration(
        Guid userSettingsId,
        UserId userId,
        AppTheme theme,
        FiatCurrency displayCurrency,
        int portfolioTaxExemptionMinimumHoldingPeriodInYears,
        string email,
        string displayName,
        byte[]? avatarBlob = null,
        string? avatarContentType = null,
        string language = "en"
    )
        : base(userSettingsId, userId, theme, avatarBlob, avatarContentType, language)
    {
        ArgumentNullException.ThrowIfNull(displayCurrency);

        DisplayCurrency = displayCurrency;
        PortfolioTaxExemptionMinimumHoldingPeriodInYears = portfolioTaxExemptionMinimumHoldingPeriodInYears;
        Email = email;
        DisplayNameValue = displayName;
    }
}