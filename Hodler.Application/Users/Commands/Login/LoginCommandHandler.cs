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
    ILoginAttemptLimiter loginAttemptLimiter,
    ITransactionService transactionService,
    ILogger<LoginCommandHandler> logger
) : CommandHandler<LoginCommand, LoginResult>(transactionService, logger)
{
    protected override async Task<LoginResult> HandleCommandAsync(
        LoginCommand request,
        CancellationToken cancellationToken
    )
    {
        var email = request.Email.Address;

        // Answer a locked account exactly like a bad password so the response cannot be
        // used to discover which addresses exist.
        if (await loginAttemptLimiter.IsLockedOutAsync(email, cancellationToken))
        {
            logger.LogWarning("Rejected a sign-in for a temporarily locked account.");
            throw new AuthenticationException("Invalid email or password.");
        }

        var user = await userAuthRepository.ValidateCredentialsAsync(
            email,
            request.Password.Value,
            cancellationToken
        );

        if (user is null)
        {
            await loginAttemptLimiter.RegisterFailureAsync(email, cancellationToken);
            throw new AuthenticationException("Invalid email or password.");
        }

        await loginAttemptLimiter.ResetAsync(email, cancellationToken);

        if (user.MustChangePassword)
        {
            // A temporary password only unlocks choosing a new one (and then two-factor, if on).
            var (passwordChangeToken, _) = jwtTokenService.GeneratePasswordChangeToken(user.Id);
            return LoginResult.PasswordChangeRequired(passwordChangeToken);
        }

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
