using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Hodler.Application.Shared.Commands;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class VerifyTwoFactorCommandHandler(
    IUserAuthRepository userAuthRepository,
    IAuthTokenIssuer authTokenIssuer,
    IJwtTokenService jwtTokenService,
    ITwoFactorChallengeStore challengeStore,
    ITransactionService transactionService,
    ILogger<VerifyTwoFactorCommandHandler> logger
) : CommandHandler<VerifyTwoFactorCommand, AuthTokens>(transactionService, logger)
{
    protected override async Task<AuthTokens> HandleCommandAsync(
        VerifyTwoFactorCommand request,
        CancellationToken cancellationToken
    )
    {
        var principal = jwtTokenService.ValidateTwoFactorChallengeToken(
            request.TwoFactorToken
        );

        var userId = principal?.FindFirst(JwtRegisteredClaimNames.Sub)?.Value;
        var jti = principal?.FindFirst(JwtRegisteredClaimNames.Jti)?.Value;
        if (string.IsNullOrEmpty(userId) || string.IsNullOrEmpty(jti))
            throw new AuthenticationException("The verification session has expired.");

        if (await challengeStore.IsConsumedAsync(jti, cancellationToken))
            throw new AuthenticationException("The verification session has expired.");

        var method = request.Method.Trim().ToLowerInvariant();
        var valid = method switch
        {
            "totp" => await userAuthRepository.VerifyTotpAsync(
                userId,
                request.Code,
                cancellationToken
            ),
            "recoverycode" => await userAuthRepository.RedeemRecoveryCodeAsync(
                userId,
                request.Code,
                cancellationToken
            ),
            _ => false
        };

        if (!valid)
            throw new AuthenticationException("Invalid verification code.");

        await challengeStore.ConsumeAsync(
            jti,
            ResolveExpiry(principal),
            cancellationToken
        );

        var user = await userAuthRepository.FindByIdAsync(userId, cancellationToken);
        if (user is null)
            throw new AuthenticationException("User not found.");

        return await authTokenIssuer.IssueTokensAsync(user, cancellationToken);
    }

    private static DateTimeOffset ResolveExpiry(ClaimsPrincipal? principal)
    {
        var raw = principal?.FindFirst(JwtRegisteredClaimNames.Exp)?.Value;
        return long.TryParse(raw, out var seconds)
            ? DateTimeOffset.FromUnixTimeSeconds(seconds)
            : DateTimeOffset.UtcNow.AddMinutes(5);
    }
}