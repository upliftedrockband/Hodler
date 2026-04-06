using Hodler.Application.Shared.Commands;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;

namespace Hodler.Application.Users.Commands.Login;

public class LoginCommandHandler(
    IUserAuthRepository userAuthRepository,
    IJwtTokenService jwtTokenService,
    ITransactionService transactionService
) : CommandHandler<LoginCommand, AuthTokens>(transactionService)
{
    protected override async Task<AuthTokens> HandleCommandAsync(
        LoginCommand request,
        CancellationToken cancellationToken
    )
    {
        var user = await userAuthRepository.ValidateCredentialsAsync(
            request.Email,
            request.Password,
            cancellationToken
        );

        if (user is null)
            throw new AuthenticationException("Invalid email or password.");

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
}
