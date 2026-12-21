using Microsoft.AspNetCore.Identity;

namespace Hodler.Integration.Repositories.Users.Entities;

public class User : IdentityUser
{
    public virtual UserSettings UserSettings { get; set; } = null!;
    public virtual ICollection<ApiKey> ApiKeys { get; set; } = null!;

    public string? DisplayName { get; set; }
    public string? RefreshTokenHash { get; set; }
    public DateTimeOffset? RefreshTokenExpiry { get; set; }

    /// <summary>
    /// The account was created or had its password reset by an administrator and must choose a
    /// new password before it can sign in normally.
    /// </summary>
    public bool MustChangePassword { get; set; }

    /// <summary>When the account was created; used to recognise the oldest account at bootstrap.</summary>
    public DateTimeOffset? CreatedAt { get; set; }
}