using Microsoft.AspNetCore.Identity;

namespace Hodler.Integration.Repositories.Users.Entities;

public class User : IdentityUser
{
    public virtual UserSettings UserSettings { get; set; } = null!;
    public virtual ICollection<ApiKey> ApiKeys { get; set; } = null!;

    public string? DisplayName { get; set; }
    public string? RefreshTokenHash { get; set; }
    public DateTimeOffset? RefreshTokenExpiry { get; set; }
}