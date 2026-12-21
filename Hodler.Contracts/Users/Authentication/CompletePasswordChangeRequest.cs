using System.ComponentModel.DataAnnotations;

namespace Hodler.Contracts.Users.Authentication;

/// <summary>Completes a forced password change started with a temporary password.</summary>
public class CompletePasswordChangeRequest
{
    [Required]
    public string PasswordChangeToken { get; set; } = string.Empty;

    [Required]
    public string NewPassword { get; set; } = string.Empty;
}
