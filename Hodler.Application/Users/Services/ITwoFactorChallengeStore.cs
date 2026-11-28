namespace Hodler.Application.Users.Services;

/// <summary>
/// Best-effort single-use tracking for two-factor challenge tokens.
/// Implementations should fail open: a cache outage must not prevent users from
/// completing the second factor.
/// </summary>
public interface ITwoFactorChallengeStore
{
    Task<bool> IsConsumedAsync(string jti, CancellationToken cancellationToken);

    Task ConsumeAsync(
        string jti,
        DateTimeOffset expiresAt,
        CancellationToken cancellationToken
    );
}
