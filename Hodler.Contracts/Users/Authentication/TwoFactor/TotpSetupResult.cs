namespace Hodler.Contracts.Users.Authentication.TwoFactor;

/// <summary>
/// Authenticator-app setup data. The shared key is shown so the user can enter
/// it manually when the QR code cannot be scanned.
/// </summary>
public class TotpSetupResult
{
    public string SharedKey { get; set; } = string.Empty;
    public string AuthenticatorUri { get; set; } = string.Empty;
}
