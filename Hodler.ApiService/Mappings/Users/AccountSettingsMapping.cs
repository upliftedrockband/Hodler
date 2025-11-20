using Corz.Extensions.Enumeration;
using Hodler.Contracts.Users;
using Hodler.Domain.Users.Models;
using Mapster;

namespace Hodler.ApiService.Mappings.Users;

public class AccountSettingsMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config
            .NewConfig<UserSettings, AccountSettingsContract>()
            .Map(dest => dest.Theme, src => src.Theme.GetDescription());
    }
}