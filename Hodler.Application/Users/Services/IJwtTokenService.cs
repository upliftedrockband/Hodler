using System.Security.Claims;

namespace Hodler.Application.Users.Services;

/// <summary>
/// Application-level interface for JWT token operations.
/// </summary>
public interface IJwtTokenService
{
    /// <summary>Generates a signed JWT access token for the given user.</summary>
    (string Token, DateTimeOffset Expiry) GenerateAccessToken(
        string userId,
        string email,
        IEnumerable<string> roles
    );

    /// <summary>Generates a cryptographically random refresh token and its expiry.</summary>
    (string Token, DateTimeOffset Expiry) GenerateRefreshToken();

    /// <summary>
    /// Validates a JWT token (ignoring lifetime) and returns the associated claims principal.
    /// Returns null when the token is structurally invalid or has an invalid signature.
    /// </summary>
    ClaimsPrincipal? ValidateAccessToken(string token);
}
