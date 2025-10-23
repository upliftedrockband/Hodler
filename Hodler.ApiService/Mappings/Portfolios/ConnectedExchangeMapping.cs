using Corz.Extensions.Enumeration;
using Hodler.Contracts.Portfolios.ConnectedExchanges;
using Hodler.Domain.Portfolios.Models.ConnectedExchanges;
using Mapster;

namespace Hodler.ApiService.Mappings.Portfolios;

public class ConnectedExchangeMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config
            .NewConfig<IConnectedExchange, ExchangeDto>()
            .MapWith(src => new ExchangeDto(
                src.Id.Value,
                src.ExchangeName,
                src.ExchangeName.GetDescription(),
                src.ConnectedSince,
                src.LastSynced
            ));
    }
}