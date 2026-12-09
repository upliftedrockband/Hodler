using Corz.Extensions.Enumeration;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Models;
using Mapster;
using Mapster.Utils;
using User = Hodler.Integration.Repositories.Users.Entities.User;

namespace Hodler.Integration.Repositories.Users.Mappings;

public class UserMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config
            .ForType<UserSettings, Entities.UserSettings>()
            .Map(dest => dest.UserSettingsId, src => src.UserSettingsId)
            .Map(dest => dest.UserId, src => src.UserId)
            .Map(dest => dest.Theme, src => src.Theme)
            .Map(dest => dest.AvatarBlob, src => src.AvatarBlob)
            .Map(dest => dest.AvatarContentType, src => src.AvatarContentType)
            .Map(dest => dest.Language, src => src.Language);

        config
            .ForType<Entities.UserSettings, UserSettings>()
            .MapWith(x => new UserSettings(
                x.UserSettingsId,
                new UserId(Guid.Parse(x.UserId)),
                x.Theme.ToEnum<AppTheme>(),
                x.AvatarBlob,
                x.AvatarContentType,
                x.Language
            ));

        config
            .ForType<User, IUser>()
            .MapWith(x =>
                new Domain.Users.Models.User(
                    new UserId(Guid.Parse(x.Id)),
                    !string.IsNullOrWhiteSpace(x.Email) ? new Email(x.Email) : new Email(x.UserName!),
                    x.UserSettings == null
                        ? null
                        : new UserSettings(
                            x.UserSettings.UserSettingsId,
                            new UserId(Guid.Parse(x.UserSettings.UserId)),
                            x.UserSettings.Theme.ToEnum<AppTheme>(),
                            x.UserSettings.AvatarBlob,
                            x.UserSettings.AvatarContentType,
                            x.UserSettings.Language
                        )
                    ,
                    x.ApiKeys
                        .Select(y => y.Adapt<ApiKey>())
                        .ToList()
                    ,
                    !string.IsNullOrWhiteSpace(x.DisplayName)
                        ? new DisplayName(x.DisplayName)
                        : null
                )
            );

        config
            .ForType<Entities.ApiKey, ApiKey>()
            .MapWith(x => new ApiKey(
                    new ApiKeyId(x.ApiKeyId),
                    Enum<ApiKeyName>.Parse(x.ApiKeyName),
                    x.Value,
                    new UserId(Guid.Parse(x.UserId)),
                    x.Secret,
                    x.Passphrase
                )
            );

        config
            .ForType<ApiKey, Entities.ApiKey>()
            .MapWith(x => new Entities.ApiKey
            {
                ApiKeyId = x.ApiKeyId.Value,
                UserId = x.UserId.ToString(),
                ApiKeyName = x.ApiKeyName.GetDescription(),
                Value = x.Value,
                Secret = x.Secret,
                Passphrase = x.Passphrase
            });
    }
}
