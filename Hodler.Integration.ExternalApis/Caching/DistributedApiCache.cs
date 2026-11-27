using System.Text.Json;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.ExternalApis.Caching;

/// <summary>
/// Read-through caching for external API calls. Crypto price endpoints are rate limited, and the
/// same ticker data is requested by every connected portfolio, so responses are shared across
/// instances through <see cref="IDistributedCache"/>.
/// </summary>
public static class DistributedApiCache
{
    /// <summary>
    /// Short default lifetime: long enough to collapse bursts of price requests into one upstream
    /// call, short enough that portfolio values stay current.
    /// </summary>
    public static readonly TimeSpan DefaultExpiration = TimeSpan.FromSeconds(20);

    private static readonly JsonSerializerOptions SerializerOptions = new(JsonSerializerDefaults.Web);

    /// <summary>
    /// Returns the cached value for <paramref name="key"/>, otherwise invokes <paramref name="factory"/>
    /// and caches its result. A failing cache (for example Redis being unreachable) degrades to
    /// calling the factory rather than failing the request.
    /// </summary>
    public static async Task<T?> GetOrCreateAsync<T>(
        this IDistributedCache cache,
        string key,
        Func<CancellationToken, Task<T>> factory,
        CancellationToken cancellationToken = default,
        TimeSpan? expiration = null,
        ILogger? logger = null
    )
    {
        ArgumentNullException.ThrowIfNull(cache);
        ArgumentException.ThrowIfNullOrWhiteSpace(key);
        ArgumentNullException.ThrowIfNull(factory);

        var cached = await TryGetAsync<T>(cache, key, logger, cancellationToken);
        if (cached is not null)
            return cached;

        var created = await factory(cancellationToken);

        if (created is not null)
            await TrySetAsync(cache, key, created, expiration ?? DefaultExpiration, logger, cancellationToken);

        return created;
    }

    private static async Task<T?> TryGetAsync<T>(
        IDistributedCache cache,
        string key,
        ILogger? logger,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var json = await cache.GetStringAsync(key, cancellationToken);

            return string.IsNullOrWhiteSpace(json)
                ? default
                : JsonSerializer.Deserialize<T>(json, SerializerOptions);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            logger?.LogWarning(ex, "Failed reading cache entry {CacheKey}; calling the API instead", key);
            return default;
        }
    }

    private static async Task TrySetAsync<T>(
        IDistributedCache cache,
        string key,
        T value,
        TimeSpan expiration,
        ILogger? logger,
        CancellationToken cancellationToken
    )
    {
        try
        {
            await cache.SetStringAsync(
                key,
                JsonSerializer.Serialize(value, SerializerOptions),
                new DistributedCacheEntryOptions { AbsoluteExpirationRelativeToNow = expiration },
                cancellationToken
            );
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            logger?.LogWarning(ex, "Failed writing cache entry {CacheKey}; the API result is still returned", key);
        }
    }
}
