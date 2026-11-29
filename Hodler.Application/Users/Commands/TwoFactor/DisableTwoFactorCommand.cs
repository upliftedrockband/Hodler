using MediatR;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class DisableTwoFactorCommand : IRequest<Unit>
{
    public string UserId { get; }
    public string Password { get; }
    public string Code { get; }

    public DisableTwoFactorCommand(string userId, string password, string code)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(userId);
        ArgumentException.ThrowIfNullOrWhiteSpace(password);
        ArgumentException.ThrowIfNullOrWhiteSpace(code);

        UserId = userId;
        Password = password;
        Code = code;
    }
}