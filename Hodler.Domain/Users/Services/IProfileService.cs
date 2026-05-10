using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Users.Services;

public interface IProfileService
{
    Task<UserProfile> GetProfileAsync(
        UserId userId,
        CancellationToken cancellationToken = default
    );

    Task ModifyDisplayNameAsync(
        UserId userId,
        DisplayName displayName,
        CancellationToken cancellationToken = default
    );

    Task SetAvatarAsync(
        UserId userId,
        byte[]? blob,
        string? contentType,
        CancellationToken cancellationToken = default
    );
}
