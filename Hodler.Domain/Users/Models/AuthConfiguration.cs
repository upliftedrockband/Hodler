namespace Hodler.Domain.Users.Models;

/// <summary>
/// Authentication-related configuration constants that belong to the domain.
/// These values drive both validation in value objects (e.g. <see cref="UserPassword"/>)
/// and infrastructure setup (e.g. Identity password options).
/// </summary>
public static class AuthConfiguration
{
    public const int PasswordMinLength = 8;
    public const bool PasswordRequireNonAlphanumeric = true;
    public const bool PasswordRequireUppercase = true;
    public const bool PasswordRequireDigit = true;
    public const bool PasswordRequireLowercase = true;

    /// <summary>Default role assigned to every newly registered user.</summary>
    public const string DefaultRole = "User";
}