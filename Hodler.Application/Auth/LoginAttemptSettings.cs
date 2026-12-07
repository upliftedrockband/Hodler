namespace Hodler.Application.Auth;

/// <summary>
/// Configuration for the per-account login lockout. Failed attempts are counted in the
/// shared cache, so every instance observes the same counter and a rollback of the login
/// transaction cannot discard the failure.
/// </summary>
public class LoginAttemptSettings
{
    /// <summary>Failures allowed inside the window before the account is locked. Zero disables the lockout.</summary>
    public int MaxFailedAttempts { get; set; } = 5;

    /// <summary>How long the counter (and therefore the lockout) lasts after the last failure.</summary>
    public int LockoutMinutes { get; set; } = 15;
}
