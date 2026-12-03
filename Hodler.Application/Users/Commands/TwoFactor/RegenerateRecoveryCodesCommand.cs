using MediatR;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class RegenerateRecoveryCodesCommand : IRequest<IReadOnlyCollection<string>>
{
    public string UserId { get; }
    public string Code { get; }

    public RegenerateRecoveryCodesCommand(string userId, string code)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(userId);
        ArgumentException.ThrowIfNullOrWhiteSpace(code);

        UserId = userId;
        Code = code;
    }
}