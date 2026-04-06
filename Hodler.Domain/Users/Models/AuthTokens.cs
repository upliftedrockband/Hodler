namespace Hodler.Domain.Users.Models;

/// <summary>
/// The result of a successful authentication operation containing issued tokens and their expiry times.
/// </summary>
public sealed record AuthTokens(
    string AccessToken,
    DateTimeOffset AccessTokenExpiry,
    string RefreshToken,
    DateTimeOffset RefreshTokenExpiry
);
