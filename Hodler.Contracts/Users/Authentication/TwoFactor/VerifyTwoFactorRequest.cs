using System.ComponentModel.DataAnnotations;

namespace Hodler.Contracts.Users.Authentication.TwoFactor;

public class VerifyTwoFactorRequest
{
    [Required]
    public string TwoFactorToken { get; set; } = string.Empty;

    [Required]
    public string Code { get; set; } = string.Empty;

    /// <summary>"totp" or "recoveryCode". Defaults to TOTP.</summary>
    public string Method { get; set; } = "totp";
}
