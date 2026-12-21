using System.ComponentModel.DataAnnotations;

namespace Hodler.Contracts.Users.Admin;

/// <summary>An account as listed in the administration screen.</summary>
public class AdminUserDto
{
    public string Id { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string? DisplayName { get; set; }
    public bool IsAdmin { get; set; }
    public bool MustChangePassword { get; set; }
    public bool TwoFactorEnabled { get; set; }
    public DateTimeOffset? CreatedAt { get; set; }
    public bool IsCurrentUser { get; set; }
}

/// <summary>Request to create an account; the user must change the returned temporary password at first sign-in.</summary>
public class CreateAdminUserRequest
{
    [Required]
    [EmailAddress]
    public string Email { get; set; } = string.Empty;

    public bool IsAdmin { get; set; }
}

public class CreatedAdminUserDto
{
    public string Id { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;

    /// <summary>Shown once; never stored in plain text.</summary>
    public string TemporaryPassword { get; set; } = string.Empty;
}

public class TemporaryPasswordDto
{
    /// <summary>Shown once; never stored in plain text.</summary>
    public string TemporaryPassword { get; set; } = string.Empty;
}

public class SetAdminRoleRequest
{
    public bool IsAdmin { get; set; }
}

/// <summary>Instance-wide settings an administrator can change.</summary>
public class InstanceSettingsDto
{
    public bool MarketFeedsEnabled { get; set; }
}

/// <summary>Public view of whether the optional market feeds are shown.</summary>
public class MarketFeedsDto
{
    public bool Enabled { get; set; }
}
