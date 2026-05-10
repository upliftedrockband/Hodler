using System.ComponentModel.DataAnnotations;
using Hodler.Domain.Users.Models;

namespace Hodler.Contracts.Users;

public class ChangePasswordRequest
{
    [Required]
    [StringLength(100, MinimumLength = AuthConfiguration.PasswordMinLength)]
    public string CurrentPassword { get; set; } = string.Empty;

    [Required]
    [StringLength(100, MinimumLength = AuthConfiguration.PasswordMinLength)]
    public string NewPassword { get; set; } = string.Empty;
}
