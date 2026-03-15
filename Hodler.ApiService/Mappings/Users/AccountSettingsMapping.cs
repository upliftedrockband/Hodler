using Corz.Extensions.Enumeration;
using Hodler.Contracts.Users;
using Hodler.Domain.Shared.Models;
using Mapster;

namespace Hodler.ApiService.Mappings.Users;

public class AccountSettingsMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config
            .NewConfig<AppConfiguration, AccountSettingsContract>()
            .Map(dest => dest.Theme, src => src.Theme.GetDescription())
            .Map(dest => dest.DisplayCurrency, src => src.DisplayCurrency)
            .Map(dest => dest.PortfolioTaxExemptionMinimumHoldingPeriod, src => src.PortfolioTaxExemptionMinimumHoldingPeriodInYears);
    }
}