using Hodler.Application.Shared.Commands;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;

namespace Hodler.Application.Users.Commands.Register;

public class RegisterCommandHandler(
    IUserAuthRepository userAuthRepository,
    IJwtTokenService jwtTokenService,
    ITransactionService transactionService
) : CommandHandler<RegisterCommand, AuthTokens>(transactionService)
{
    protected override async Task<AuthTokens> HandleCommandAsync(
        RegisterCommand request,
        CancellationToken cancellationToken
    )
    {
        var user = await userAuthRepository.RegisterAsync(
            request.Email,
            request.Password,
            cancellationToken
        );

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
