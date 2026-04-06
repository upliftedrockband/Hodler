using Hodler.Application.Users.Commands;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;

namespace Hodler.Application.Users.Services;

/// <summary>
/// Shared service for issuing a new access/refresh token pair for a given user.
/// Used by Register, Login, and RefreshToken command handlers to eliminate duplication.
/// </summary>
public interface IAuthTokenIssuer
{
    Task<AuthTokens> IssueTokensAsync(AuthUserData user, CancellationToken cancellationToken);
}

public class AuthTokenIssuer(
    IUserAuthRepository userAuthRepository,
    IJwtTokenService jwtTokenService
) : IAuthTokenIssuer
{
    public async Task<AuthTokens> IssueTokensAsync(
        AuthUserData user,
        CancellationToken cancellationToken
    )
    {
        var roles = await userAuthRepository.GetRolesAsync(user.Id, cancellationToken);

        var (accessToken, accessTokenExpiry) = jwtTokenService.GenerateAccessToken(
            user.Id,
            user.Email,
            roles
        );

        var (refreshToken, refreshTokenExpiry) = jwtTokenService.GenerateRefreshToken();

        await userAuthRepository.UpdateRefreshTokenAsync(
            user.Id,
            AuthTokenHelper.HashToken(refreshToken),
            refreshTokenExpiry,
            cancellationToken
        );

        return new AuthTokens(accessToken, accessTokenExpiry, refreshToken, refreshTokenExpiry);
    }
}
