namespace Hodler.Contracts.Users.Authentication.TwoFactor;

/// <summary>
/// Current two-factor authentication state for the signed-in account.
/// </summary>
public class TwoFactorStatusResult
{
    public bool TotpEnabled { get; set; }
    public int RecoveryCodesRemaining { get; set; }
    public string[] Methods { get; set; } = [];
}
