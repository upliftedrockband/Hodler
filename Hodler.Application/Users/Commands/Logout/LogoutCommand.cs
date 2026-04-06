using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.Logout;

public class LogoutCommand : IRequest<bool>
{
    public UserId UserId { get; }

    public LogoutCommand(UserId userId)
    {
        ArgumentNullException.ThrowIfNull(userId);
        UserId = userId;
    }
}
