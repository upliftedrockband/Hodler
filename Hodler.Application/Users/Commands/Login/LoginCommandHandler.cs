using Hodler.Application.Shared.Commands;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.Login;

public class LoginCommandHandler(
    IUserAuthRepository userAuthRepository,
    IAuthTokenIssuer authTokenIssuer,
    IJwtTokenService jwtTokenService,
    ITransactionService transactionService,
    ILogger<LoginCommandHandler> logger
) : CommandHandler<LoginCommand, LoginResult>(transactionService, logger)
{
    protected override async Task<LoginResult> HandleCommandAsync(
        LoginCommand request,
        CancellationToken cancellationToken
    )
    {
        var user = await userAuthRepository.ValidateCredentialsAsync(
            request.Email.Address,
            request.Password.Value,
            cancellationToken
        );

        if (user is null)
            throw new AuthenticationException("Invalid email or password.");

        var twoFactor = await userAuthRepository.GetTwoFactorStateAsync(
            user.Id,
            cancellationToken
        );

        if (twoFactor.TotpEnabled)
        {
            var (challengeToken, _) = jwtTokenService.GenerateTwoFactorChallengeToken(user.Id);
            return LoginResult.TwoFactorRequired(challengeToken, twoFactor.Methods);
        }

        return LoginResult.Authenticated(
            await authTokenIssuer.IssueTokensAsync(user, cancellationToken)
        );
    }
}
