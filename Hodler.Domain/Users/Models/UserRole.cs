namespace Hodler.Domain.Users.Models;

/// <summary>Identity role names used by Hodler.</summary>
public static class UserRole
{
    /// <summary>Can manage other accounts and instance settings. Every instance has at least one.</summary>
    public const string Admin = "Admin";

    public static readonly IReadOnlyList<string> All = [Admin];
}
