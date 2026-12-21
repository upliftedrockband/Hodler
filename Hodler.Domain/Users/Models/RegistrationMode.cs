namespace Hodler.Domain.Users.Models;

/// <summary>
/// Who may create an account on this instance.
/// </summary>
public enum RegistrationMode
{
    /// <summary>Anyone who can reach the instance may sign up. The historic default.</summary>
    Open,

    /// <summary>
    /// Only the first account may be created; sign-up closes as soon as one account exists.
    /// One-click and app-store installs use this so a freshly deployed, publicly reachable
    /// instance belongs to whoever opens it first (its owner) and nobody else.
    /// </summary>
    FirstUserOnly,

    /// <summary>Nobody may sign up. Existing accounts keep working.</summary>
    Closed
}

/// <summary>
/// Whether sign-up is currently possible, as reported to clients and enforced on registration.
/// </summary>
public sealed record RegistrationStatus(RegistrationMode Mode, bool IsOpen)
{
    /// <summary>Resolves whether <paramref name="mode"/> admits a new account right now.</summary>
    public static RegistrationStatus For(RegistrationMode mode, bool anyUserExists) =>
        new(
            mode,
            mode switch
            {
                RegistrationMode.Open => true,
                RegistrationMode.FirstUserOnly => !anyUserExists,
                RegistrationMode.Closed => false,
                _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, "Unknown registration mode.")
            }
        );
}
