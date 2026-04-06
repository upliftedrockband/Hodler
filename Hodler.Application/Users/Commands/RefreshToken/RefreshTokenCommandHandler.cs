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

        if (!IsRefreshTokenValid(user, request.RefreshToken))
            throw new AuthenticationException("Invalid or expired refresh token.");

        return await IssueTokensAsync(user, cancellationToken);
    }

    private async Task<AuthTokens> IssueTokensAsync(AuthUserData user, CancellationToken cancellationToken)
    {
        var roles = await userAuthRepository.GetRolesAsync(user.Id, cancellationToken);

        var (accessToken, accessTokenExpiry) = jwtTokenService.GenerateAccessToken(user.Id, user.Email, roles);
        var (refreshToken, refreshTokenExpiry) = jwtTokenService.GenerateRefreshToken();

        await userAuthRepository.UpdateRefreshTokenAsync(
            user.Id,
            AuthTokenHelper.HashToken(refreshToken),
            refreshTokenExpiry,
            cancellationToken
        );

        return new AuthTokens(accessToken, accessTokenExpiry, refreshToken, refreshTokenExpiry);
    }

    private static bool IsRefreshTokenValid(AuthUserData user, string incomingToken)
    {
        if (string.IsNullOrEmpty(user.RefreshTokenHash) || user.RefreshTokenExpiry is null)
            return false;

        if (user.RefreshTokenExpiry < DateTimeOffset.UtcNow)
            return false;

        return AuthTokenHelper.VerifyToken(incomingToken, user.RefreshTokenHash);
    }
}
