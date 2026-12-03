using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.UploadAvatar;

public class UploadAvatarCommand : IRequest<UserProfile>
{
    public UserId UserId { get; }
    public AvatarImage Avatar { get; }

    public UploadAvatarCommand(UserId userId, AvatarImage avatar)
    {
        ArgumentNullException.ThrowIfNull(userId);
        ArgumentNullException.ThrowIfNull(avatar);

        UserId = userId;
        Avatar = avatar;
    }
}
