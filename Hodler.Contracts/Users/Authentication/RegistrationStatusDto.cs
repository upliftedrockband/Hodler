namespace Hodler.Contracts.Users.Authentication;

/// <summary>
/// Returned by <c>GET /api/Auth/registration</c> so a signed-out client can hide
/// "Create account" on an instance that does not accept new accounts.
/// </summary>
public class RegistrationStatusDto
{
    /// <summary>"Open", "FirstUserOnly" or "Closed".</summary>
    public string Mode { get; set; } = string.Empty;

    /// <summary>Whether a new account can be created right now.</summary>
    public bool Open { get; set; }
}
