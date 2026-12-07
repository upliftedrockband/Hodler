namespace Hodler.Application.Users.Services;

/// <summary>
/// Tracks failed sign-in attempts per account so a password can only be guessed a bounded
/// number of times. The counter lives outside the login transaction; otherwise the
/// authentication failure that rejects a bad password would roll the increment back with it.
/// </summary>
public interface ILoginAttemptLimiter
{
    /// <summary>True when the account has reached the failure limit and is temporarily locked.</summary>
    Task<bool> IsLockedOutAsync(string email, CancellationToken cancellationToken = default);

    /// <summary>Records one failed attempt and (re)starts the lockout window.</summary>
    Task RegisterFailureAsync(string email, CancellationToken cancellationToken = default);

    /// <summary>Clears the counter after a successful sign-in.</summary>
    Task ResetAsync(string email, CancellationToken cancellationToken = default);
}
