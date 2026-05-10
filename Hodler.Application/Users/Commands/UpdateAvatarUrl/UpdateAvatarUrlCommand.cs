using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.UpdateAvatarUrl;

public class UpdateAvatarUrlCommand : IRequest<UserProfile>
{
    public UserId UserId { get; }
    public string? AvatarUrl { get; }

    public UpdateAvatarUrlCommand(UserId userId, string? avatarUrl)
    {
        ArgumentNullException.ThrowIfNull(userId);

        UserId = userId;
        AvatarUrl = avatarUrl;
    }
}
