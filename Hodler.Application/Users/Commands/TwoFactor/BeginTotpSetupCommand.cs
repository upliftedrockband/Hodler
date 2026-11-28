using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class BeginTotpSetupCommand : IRequest<TotpSetup>
{
    public string UserId { get; }

    public BeginTotpSetupCommand(string userId)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(userId);
        UserId = userId;
    }
}