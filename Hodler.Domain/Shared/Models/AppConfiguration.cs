using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Shared.Models;

public class AppConfiguration : UserSettings
{
    public FiatCurrency DisplayCurrency { get; }
    public int PortfolioTaxExemptionMinimumHoldingPeriodInYears { get; }

    public AppConfiguration(
        Guid userSettingsId,
        UserId userId,
        AppTheme theme,
        FiatCurrency displayCurrency,
        int portfolioTaxExemptionMinimumHoldingPeriodInYears
    )
        : base(userSettingsId, userId, theme)
    {
        ArgumentNullException.ThrowIfNull(displayCurrency);

        DisplayCurrency = displayCurrency;
        PortfolioTaxExemptionMinimumHoldingPeriodInYears = portfolioTaxExemptionMinimumHoldingPeriodInYears;
    }
}