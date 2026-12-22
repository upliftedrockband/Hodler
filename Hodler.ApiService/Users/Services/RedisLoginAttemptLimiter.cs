using System.Globalization;
using Hodler.Application.Auth;
using Hodler.Application.Users.Services;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Users.Services;

/// <summary>
/// Counts failed sign-ins in the shared Redis cache. Keeping the counter out of the database
/// transaction matters: <c>LoginCommandHandler</c> rolls back when the password is wrong, and
/// an increment written through the same DbContext would be rolled back too.
/// </summary>
public sealed class RedisLoginAttemptLimiter(
    IDistributedCache cache,
    IOptions<LoginAttemptSettings> settings,
    ILogger<RedisLoginAttemptLimiter> logger
) : ILoginAttemptLimiter
{
    private const string KeyPrefix = "auth:login:fail:";

    private readonly LoginAttemptSettings _settings = settings.Value;

    public async Task<bool> IsLockedOutAsync(
        string email,
        CancellationToken cancellationToken = default
    )
    {
        if (_settings.MaxFailedAttempts <= 0)
            return false;

        try
        {
            var value = await cache.GetStringAsync(Key(email), cancellationToken);

            return int.TryParse(value, NumberStyles.Integer, CultureInfo.InvariantCulture, out var count)
                   && count >= _settings.MaxFailedAttempts;
        }
        catch (Exception exception)
        {
            // The controller-level rate limiter still bounds guesses while the cache is
            // unavailable, so fail open instead of locking every account out.
            logger.LogWarning(
                "Could not read the login attempt counter for an account ({ExceptionType}).",
                exception.GetType().Name
            );
            return false;
        }
    }

    public async Task RegisterFailureAsync(
        string email,
        CancellationToken cancellationToken = default
    )
    {
        if (_settings.MaxFailedAttempts <= 0)
            return;

        try
        {
            var key = Key(email);
            var value = await cache.GetStringAsync(key, cancellationToken);
            var count = int.TryParse(value, NumberStyles.Integer, CultureInfo.InvariantCulture, out var parsed)
                ? parsed + 1
                : 1;

            await cache.SetStringAsync(
                key,
                count.ToString(CultureInfo.InvariantCulture),
                new DistributedCacheEntryOptions
                {
                    AbsoluteExpirationRelativeToNow = TimeSpan.FromMinutes(
                        Math.Max(1, _settings.LockoutMinutes)
                    ),
                },
                cancellationToken
            );
        }
        catch (Exception exception)
        {
            logger.LogWarning(
                "Could not record a failed login attempt ({ExceptionType}).",
                exception.GetType().Name
            );
        }
    }

    public async Task ResetAsync(string email, CancellationToken cancellationToken = default)
    {
        try
        {
            await cache.RemoveAsync(Key(email), cancellationToken);
        }
        catch (Exception exception)
        {
            logger.LogWarning(
                "Could not reset the login attempt counter ({ExceptionType}).",
                exception.GetType().Name
            );
        }
    }

    private static string Key(string email) =>
        KeyPrefix + email.Trim().ToLowerInvariant();
}
