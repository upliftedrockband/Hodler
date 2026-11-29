using System.Globalization;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.ExternalApis.Caching;

/// <summary>
/// Remembers that an external API told us to stop calling it (HTTP 429 or a quota error) so later
/// requests fail fast instead of spending the remaining quota and flooding the log. The pause is
/// stored in <see cref="IDistributedCache"/>, so every instance observes the same window and a
/// restart does not immediately hammer the API again.
/// </summary>
public sealed class ExternalApiQuotaGate(
    IDistributedCache cache,
    ILogger<ExternalApiQuotaGate> logger
)
{
    // Providers may report resets far in the future (or not at all). Thirty days is the longest
    // window any supported provider uses, so there is no point in pausing longer.
    private static readonly TimeSpan MaximumPause = TimeSpan.FromDays(31);

    private const string KeyPrefix = "external-apis:quota:";

    /// <summary>
    /// Returns the instant until which <paramref name="api"/> asked to be left alone, or
    /// <c>null</c> when requests may be attempted.
    /// </summary>
    public async Task<DateTimeOffset?> GetPausedUntilAsync(
        string api,
        CancellationToken cancellationToken = default
    )
    {
        var raw = await TryGetAsync(KeyPrefix + api, cancellationToken);

        if (string.IsNullOrWhiteSpace(raw))
            return null;

        if (!DateTimeOffset.TryParse(
                raw,
                CultureInfo.InvariantCulture,
                DateTimeStyles.None,
                out var pausedUntil
            ))
            return null;

        return pausedUntil > DateTimeOffset.UtcNow ? pausedUntil : null;
    }

    public Task PauseUntilAsync(
        string api,
        DateTimeOffset until,
        CancellationToken cancellationToken = default
    )
    {
        var now = DateTimeOffset.UtcNow;

        if (until <= now)
            return Task.CompletedTask;

        if (until - now > MaximumPause)
            until = now + MaximumPause;

        return TrySetAsync(
            KeyPrefix + api,
            until.ToString("O", CultureInfo.InvariantCulture),
            until - now,
            cancellationToken
        );
    }

    public Task PauseForAsync(
        string api,
        TimeSpan duration,
        CancellationToken cancellationToken = default
    ) => PauseUntilAsync(api, DateTimeOffset.UtcNow + duration, cancellationToken);

    private async Task<string?> TryGetAsync(string key, CancellationToken cancellationToken)
    {
        try
        {
            return await cache.GetStringAsync(key, cancellationToken);
        }
        catch (Exception exception) when (exception is not OperationCanceledException)
        {
            // Without Redis the gate degrades to "not paused"; the client still protects itself
            // with its own cooldown and only an exhausted quota is at stake.
            logger.LogWarning(exception, "Could not read the quota state for {CacheKey}", key);
            return null;
        }
    }

    private async Task TrySetAsync(
        string key,
        string value,
        TimeSpan expiration,
        CancellationToken cancellationToken
    )
    {
        if (expiration <= TimeSpan.Zero)
            return;

        try
        {
            await cache.SetStringAsync(
                key,
                value,
                new DistributedCacheEntryOptions { AbsoluteExpirationRelativeToNow = expiration },
                cancellationToken
            );
        }
        catch (Exception exception) when (exception is not OperationCanceledException)
        {
            logger.LogWarning(exception, "Could not persist the quota state for {CacheKey}", key);
        }
    }
}
