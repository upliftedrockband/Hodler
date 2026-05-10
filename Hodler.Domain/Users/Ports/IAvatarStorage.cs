using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Users.Ports;

public interface IAvatarStorage
{
    Task<string> SaveAvatarAsync(AvatarImage avatar, UserId userId, CancellationToken cancellationToken = default);
    Task DeleteAvatarAsync(string avatarUrl, CancellationToken cancellationToken = default);
}
