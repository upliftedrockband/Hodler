using Hodler.Contracts.Users;
using Hodler.Domain.Users.Models;
using Mapster;

namespace Hodler.ApiService.Mappings.Users;

public class ProfileMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config
            .ForType<UserProfile, ProfileResponse>()
            .Map(dest => dest.UserId, src => src.UserId.Value.ToString());
    }
}
