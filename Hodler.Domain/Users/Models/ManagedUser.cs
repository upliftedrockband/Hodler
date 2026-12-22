namespace Hodler.Domain.Users.Models;

/// <summary>An account as the administration screen sees it.</summary>
public sealed record ManagedUser(
    string Id,
    string Email,
    string? DisplayName,
    bool IsAdmin,
    bool MustChangePassword,
    bool TwoFactorEnabled,
    DateTimeOffset? CreatedAt
);

/// <summary>A newly created account together with the one-time temporary password shown to the admin.</summary>
public sealed record CreatedUser(string Id, string Email, string TemporaryPassword);
