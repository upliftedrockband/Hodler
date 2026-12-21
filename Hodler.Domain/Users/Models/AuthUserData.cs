namespace Hodler.Domain.Users.Models;

/// <summary>
/// Read-only user data returned from auth-specific repository operations.
/// </summary>
public sealed record AuthUserData(
    string Id,
    string Email,
    string? DisplayName,
    string? RefreshTokenHash,
    DateTimeOffset? RefreshTokenExpiry,
    bool MustChangePassword = false
);
