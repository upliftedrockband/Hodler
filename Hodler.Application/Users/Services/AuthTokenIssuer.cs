using Hodler.Application.Users.Commands;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;

namespace Hodler.Application.Users.Services;

public class AuthTokenIssuer(
    IUserAuthRepository userAuthRepository,
    IJwtTokenService jwtTokenService
) : IAuthTokenIssuer
{
    public async Task<AuthTokens> IssueTokensAsync(
        AuthUserData user,
        CancellationToken cancellationToken = default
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
