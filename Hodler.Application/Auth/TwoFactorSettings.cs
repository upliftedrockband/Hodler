namespace Hodler.Application.Auth;

/// <summary>
/// Configuration for TOTP setup and recovery codes.
/// </summary>
public class TwoFactorSettings
{
    /// <summary>The issuer shown in the authenticator app. Defaults to "Hodler".</summary>
    public string Issuer { get; set; } = "Hodler";

    /// <summary>The number of single-use recovery codes generated on enable.</summary>
    public int RecoveryCodeCount { get; set; } = 10;
}
