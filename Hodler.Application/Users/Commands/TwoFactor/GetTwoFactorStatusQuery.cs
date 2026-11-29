using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class GetTwoFactorStatusQuery : IRequest<TwoFactorState>
{
    public string UserId { get; }

    public GetTwoFactorStatusQuery(string userId)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(userId);
        UserId = userId;
    }
}