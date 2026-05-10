using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.ChangePassword;

public class ChangePasswordCommand : IRequest<bool>
{
    public UserId UserId { get; }
    public UserPassword CurrentPassword { get; }
    public UserPassword NewPassword { get; }

    public ChangePasswordCommand(UserId userId, UserPassword currentPassword, UserPassword newPassword)
    {
        ArgumentNullException.ThrowIfNull(userId);
        ArgumentNullException.ThrowIfNull(currentPassword);
        ArgumentNullException.ThrowIfNull(newPassword);

        UserId = userId;
        CurrentPassword = currentPassword;
        NewPassword = newPassword;
    }
}
