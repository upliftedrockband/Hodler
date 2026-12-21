using System.ComponentModel.DataAnnotations;

namespace Hodler.Contracts.Users.Authentication;

/// <summary>Confirms a self-service account deletion.</summary>
public class DeleteAccountRequest
{
    [Required]
    public string Password { get; set; } = string.Empty;

    /// <summary>Authenticator or recovery code; required when two-factor authentication is enabled.</summary>
    public string? TwoFactorCode { get; set; }
}
