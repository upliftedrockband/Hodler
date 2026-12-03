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
            .NewConfig<FiatCurrency, FiatCurrencyContract>()
            .MapWith(src => new FiatCurrencyContract
            {
                Id = (Hodler.Contracts.Shared.FiatCurrency)src.Id,
                Ticker = src.Ticker,
                Symbol = src.Symbol
            });

        config
            .NewConfig<AppConfiguration, AccountSettingsContract>()
            .Map(dest => dest.Theme, src => src.Theme.GetDescription())
            .Map(dest => dest.DisplayCurrency, src => src.DisplayCurrency)
            .Map(dest => dest.PortfolioTaxExemptionMinimumHoldingPeriod, src => src.PortfolioTaxExemptionMinimumHoldingPeriodInYears)
            .Map(dest => dest.Email, src => src.Email)
            .Map(dest => dest.DisplayName, src => src.DisplayNameValue)
            .Map(dest => dest.AvatarBase64, src => src.AvatarBlob != null ? Convert.ToBase64String(src.AvatarBlob) : null)
            .Map(dest => dest.AvatarContentType, src => src.AvatarContentType)
            .Map(dest => dest.Language, src => src.Language);
    }
}