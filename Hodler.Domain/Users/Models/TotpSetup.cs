namespace Hodler.Domain.Users.Models;

/// <summary>
/// Authenticator-app setup data. The shared key is shown once so the user can
/// enter it manually when the QR code cannot be scanned.
/// </summary>
public sealed record TotpSetup(
    string SharedKey,
    string AuthenticatorUri
);
