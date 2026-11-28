using Hodler.Application.Users.Services;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.ApiService.Users.Services;

/// <summary>
/// Stores consumed two-factor challenge ids in the shared Redis cache.
/// </summary>
public class RedisTwoFactorChallengeStore(IDistributedCache cache)
    : ITwoFactorChallengeStore
{
    private const string KeyPrefix = "2fa:used:";

    public async Task<bool> IsConsumedAsync(
        string jti,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var value = await cache.GetStringAsync(KeyPrefix + jti, cancellationToken);
            return value is not null;
        }
        catch
        {
            // Fail open: a cache outage must not lock users out of the challenge.
            return false;
        }
    }

    public async Task ConsumeAsync(
        string jti,
        DateTimeOffset expiresAt,
        CancellationToken cancellationToken
    )
    {
        var ttl = expiresAt - DateTimeOffset.UtcNow;
        if (ttl <= TimeSpan.Zero)
            return;

        try
        {
            await cache.SetStringAsync(
                KeyPrefix + jti,
                "1",
                new DistributedCacheEntryOptions
                {
                    AbsoluteExpirationRelativeToNow = ttl,
                },
                cancellationToken
            );
        }
        catch
        {
            // Best-effort only.
        }
    }
}
