using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.RefreshToken;

public class RefreshTokenCommand : IRequest<AuthTokens>
{
    /// <summary>
    /// The expired access token. Used to derive the user identity on both web and mobile clients.
    /// </summary>
    public string ExpiredAccessToken { get; }

    /// <summary>
    /// The refresh token provided by the client (from the request body for mobile, or from cookie for web).
    /// </summary>
    public string RefreshToken { get; }

    public RefreshTokenCommand(string expiredAccessToken, string refreshToken)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(expiredAccessToken);
        ArgumentException.ThrowIfNullOrWhiteSpace(refreshToken);

        ExpiredAccessToken = expiredAccessToken;
        RefreshToken = refreshToken;
    }
}
