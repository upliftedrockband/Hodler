using MediatR;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class EnableTotpCommand : IRequest<IReadOnlyCollection<string>>
{
    public string UserId { get; }
    public string Code { get; }

    public EnableTotpCommand(string userId, string code)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(userId);
        ArgumentException.ThrowIfNullOrWhiteSpace(code);

        UserId = userId;
        Code = code;
    }
}