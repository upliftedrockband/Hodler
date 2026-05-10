using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.UpdateProfile;

public class UpdateProfileCommand : IRequest<bool>
{
    public UserId UserId { get; }
    public string? DisplayName { get; }

    public UpdateProfileCommand(UserId userId, string? displayName)
    {
        ArgumentNullException.ThrowIfNull(userId);

        UserId = userId;
        DisplayName = displayName;
    }
}
