using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class VerifyTwoFactorCommand : IRequest<AuthTokens>
{
    public string TwoFactorToken { get; }
    public string Code { get; }
    public string Method { get; }

    public VerifyTwoFactorCommand(string twoFactorToken, string code, string method)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(twoFactorToken);
        ArgumentException.ThrowIfNullOrWhiteSpace(code);

        TwoFactorToken = twoFactorToken;
        Code = code;
        Method = method;
    }
}