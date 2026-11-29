using System.ComponentModel.DataAnnotations;

namespace Hodler.Contracts.Users.Authentication.TwoFactor;

public class EnableTotpRequest
{
    [Required]
    public string Code { get; set; } = string.Empty;
}

public class DisableTwoFactorRequest
{
    [Required]
    public string Password { get; set; } = string.Empty;

    [Required]
    public string Code { get; set; } = string.Empty;
}

public class RegenerateRecoveryCodesRequest
{
    [Required]
    public string Code { get; set; } = string.Empty;
}
