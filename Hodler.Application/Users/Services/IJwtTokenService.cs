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
    /// Generates a short-lived token that proves the password step succeeded but
    /// cannot be used as an access token.
    /// </summary>
    (string Token, DateTimeOffset Expiry) GenerateTwoFactorChallengeToken(string userId);

    /// <summary>
    /// Validates a two-factor challenge token. Returns null when the token is
    /// expired, malformed, or not a challenge token.
    /// </summary>
    ClaimsPrincipal? ValidateTwoFactorChallengeToken(string token);

    /// <summary>
    /// Generates a short-lived token proving the account signed in with a temporary password and
    /// may only choose a new password. It is not an access token.
    /// </summary>
    (string Token, DateTimeOffset Expiry) GeneratePasswordChangeToken(string userId);

    /// <summary>Validates a password-change token; null when expired, malformed or another purpose.</summary>
    ClaimsPrincipal? ValidatePasswordChangeToken(string token);

    /// <summary>
    /// Validates a JWT token (ignoring lifetime) and returns the associated claims principal.
    /// Returns null when the token is structurally invalid or has an invalid signature.
    /// </summary>
    ClaimsPrincipal? ValidateAccessToken(string token);
}
