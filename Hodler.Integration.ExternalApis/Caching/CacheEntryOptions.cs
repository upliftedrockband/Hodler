using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Caching;

/// <summary>
/// Builds the entry options every cached external response uses, so lifetimes are
/// expressed in one place instead of being spelled as a new
/// <see cref="DistributedCacheEntryOptions"/> at each call site.
/// </summary>
public static class CacheEntryOptions
{
    /// <summary>An entry that lives for <paramref name="lifetime"/> from now.</summary>
    public static DistributedCacheEntryOptions ExpiresIn(TimeSpan lifetime) =>
        new() { AbsoluteExpirationRelativeToNow = lifetime };

    /// <summary>
    /// An entry that expires once it has gone unused for <paramref name="lifetime"/>,
    /// for caches that are refreshed by reads rather than replaced on a timer.
    /// </summary>
    public static DistributedCacheEntryOptions Sliding(TimeSpan lifetime) =>
        new() { SlidingExpiration = lifetime };
}
