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
            .Map(dest => dest.UserId, src => src.UserId.Value.ToString())
            .Map(dest => dest.Email, src => src.Email.Value)
            .Map(dest => dest.DisplayName, src => src.DisplayName.Value)
            .Map(dest => dest.AvatarBase64,
                src => src.AvatarBlob != null ? Convert.ToBase64String(src.AvatarBlob) : null,
                src => src.AvatarBlob != null)
            .Map(dest => dest.AvatarContentType, src => src.AvatarContentType);
    }
}
