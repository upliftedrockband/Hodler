using System.Security.Claims;
using Hodler.Application.Shared.Commands;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;

namespace Hodler.Application.Users.Commands.RefreshToken;

public class RefreshTokenCommandHandler(
    IUserAuthRepository userAuthRepository,
    IAuthTokenIssuer authTokenIssuer,
    IJwtTokenService jwtTokenService,
    ITransactionService transactionService
) : CommandHandler<RefreshTokenCommand, AuthTokens>(transactionService)
{
    protected override async Task<AuthTokens> HandleCommandAsync(
        RefreshTokenCommand request,
        CancellationToken cancellationToken
    )
    {
        var principal = jwtTokenService.ValidateAccessToken(request.ExpiredAccessToken);
        var userId = principal?.FindFirst(ClaimTypes.NameIdentifier)?.Value;

        if (string.IsNullOrEmpty(userId))
            throw new AuthenticationException("Unable to identify user from access token.");

        var user = await userAuthRepository.FindByIdAsync(userId, cancellationToken);

        if (user is null)
            throw new AuthenticationException("User not found.");

        if (!IsRefreshTokenValidAndNotExpired(user, request.RefreshToken))
            throw new AuthenticationException("Invalid or expired refresh token.");

        return await authTokenIssuer.IssueTokensAsync(user, cancellationToken);
    }

    private static bool IsRefreshTokenValidAndNotExpired(AuthUserData user, string incomingToken)
    {
        if (string.IsNullOrEmpty(user.RefreshTokenHash) || user.RefreshTokenExpiry is null)
            return false;

        if (user.RefreshTokenExpiry < DateTimeOffset.UtcNow)
            return false;

        return AuthTokenHelper.VerifyToken(incomingToken, user.RefreshTokenHash);
    }
}
