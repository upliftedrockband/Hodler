using Hodler.Contracts.Users;
using Hodler.Domain.Shared.Models;
using Mapster;

namespace Hodler.ApiService.Mappings.Shared;

public class FiatCurrencyMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config
            .NewConfig<FiatCurrency, FiatCurrencyContract>()
            .Map(dest => dest.Id, src => src.Id)
            .Map(dest => dest.Ticker, src => src.Ticker)
            .Map(dest => dest.Symbol, src => src.Symbol);

        config
            .NewConfig<FiatCurrencyContract, FiatCurrency>()
            .MapWith(x => FiatCurrency.GetById((int)x.Id));

    }
}