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
        string? displayName,
        CancellationToken cancellationToken = default
    );

    Task ChangeUserAvatarAsync(
        UserId userId,
        string? avatarUrl,
        CancellationToken cancellationToken = default
    );
}
