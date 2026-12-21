using System.IdentityModel.Tokens.Jwt;
using Hodler.Application.Shared.Commands;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.CompletePasswordChange;

public class CompletePasswordChangeCommandHandler(
    IUserAdministrationRepository userAdministrationRepository,
    IUserAuthRepository userAuthRepository,
    IAuthTokenIssuer authTokenIssuer,
    IJwtTokenService jwtTokenService,
    ITwoFactorChallengeStore challengeStore,
    ITransactionService transactionService,
    ILogger<CompletePasswordChangeCommandHandler> logger
) : CommandHandler<CompletePasswordChangeCommand, LoginResult>(transactionService, logger)
{
    public const string ExpiredMessage = "The password change session has expired. Sign in again.";

    protected override async Task<LoginResult> HandleCommandAsync(
        CompletePasswordChangeCommand request,
        CancellationToken cancellationToken
    )
    {
        var principal = jwtTokenService.ValidatePasswordChangeToken(request.PasswordChangeToken);
        var userId = principal?.FindFirst(JwtRegisteredClaimNames.Sub)?.Value;
        var jti = principal?.FindFirst(JwtRegisteredClaimNames.Jti)?.Value;

        if (string.IsNullOrEmpty(userId) || string.IsNullOrEmpty(jti))
            throw new AuthenticationException(ExpiredMessage);

        if (await challengeStore.IsConsumedAsync(jti, cancellationToken))
            throw new AuthenticationException(ExpiredMessage);

        // Domain and validation failures roll the transaction back, so the token stays usable
        // for a retry with a password that matches the policy.
        await userAdministrationRepository.CompletePasswordChangeAsync(
            userId,
            request.NewPassword.Value,
            cancellationToken
        );

        await challengeStore.ConsumeAsync(jti, ResolveExpiry(principal), cancellationToken);

        var user = await userAuthRepository.FindByIdAsync(userId, cancellationToken);
        if (user is null)
            throw new AuthenticationException(ExpiredMessage);

        var twoFactor = await userAuthRepository.GetTwoFactorStateAsync(userId, cancellationToken);
        if (twoFactor.TotpEnabled)
        {
            var (challengeToken, _) = jwtTokenService.GenerateTwoFactorChallengeToken(userId);
            return LoginResult.TwoFactorRequired(challengeToken, twoFactor.Methods);
        }

        return LoginResult.Authenticated(await authTokenIssuer.IssueTokensAsync(user, cancellationToken));
    }

    private static DateTimeOffset ResolveExpiry(System.Security.Claims.ClaimsPrincipal principal)
    {
        var raw = principal.FindFirst(JwtRegisteredClaimNames.Exp)?.Value;
        return long.TryParse(raw, out var seconds)
            ? DateTimeOffset.FromUnixTimeSeconds(seconds)
            : DateTimeOffset.UtcNow.AddMinutes(5);
    }
}
