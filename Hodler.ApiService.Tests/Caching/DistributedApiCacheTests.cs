using Hodler.Integration.ExternalApis.Caching;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.ApiService.Tests.Caching;

public class DistributedApiCacheTests
{
    [Fact]
    public async Task GetOrCreateAsync_WhenNotCached_InvokesFactoryAndStoresWithDefaultExpiry()
    {
        // Arrange
        var cache = new RecordingDistributedCache();
        var factoryCalls = 0;

        // Act
        var value = await cache.GetOrCreateAsync(
            "prices",
            _ =>
            {
                factoryCalls++;
                return Task.FromResult<Dictionary<string, decimal>>(new() { ["BTC"] = 50_000m });
            }
        );

        // Assert
        Assert.Equal(1, factoryCalls);
        Assert.NotNull(value);
        Assert.Equal(50_000m, value!["BTC"]);
        Assert.Equal(TimeSpan.FromSeconds(20), DistributedApiCache.DefaultExpiration);
        Assert.Equal(
            DistributedApiCache.DefaultExpiration,
            cache.LastOptions?.AbsoluteExpirationRelativeToNow
        );
    }

    [Fact]
    public async Task GetOrCreateAsync_WhenCached_ReturnsCachedValueWithoutInvokingFactory()
    {
        // Arrange
        var cache = new RecordingDistributedCache();
        var factoryCalls = 0;

        Task<Dictionary<string, decimal>> Factory(CancellationToken _)
        {
            factoryCalls++;
            return Task.FromResult<Dictionary<string, decimal>>(new() { ["BTC"] = 50_000m });
        }

        await cache.GetOrCreateAsync("prices", Factory);

        // Act
        var value = await cache.GetOrCreateAsync("prices", Factory);

        // Assert
        Assert.Equal(1, factoryCalls);
        Assert.Equal(50_000m, value!["BTC"]);
    }

    [Fact]
    public async Task GetOrCreateAsync_WhenCacheIsUnavailable_FallsBackToTheFactory()
    {
        // Arrange
        var cache = new ThrowingDistributedCache();

        // Act
        var value = await cache.GetOrCreateAsync(
            "prices",
            _ => Task.FromResult<Dictionary<string, decimal>>(new() { ["BTC"] = 50_000m })
        );

        // Assert
        Assert.Equal(50_000m, value!["BTC"]);
    }

    private sealed class RecordingDistributedCache : IDistributedCache
    {
        private readonly Dictionary<string, byte[]> _entries = [];

        public DistributedCacheEntryOptions? LastOptions { get; private set; }

        public byte[]? Get(string key) =>
            _entries.TryGetValue(key, out var value) ? value : null;

        public Task<byte[]?> GetAsync(string key, CancellationToken token = default) =>
            Task.FromResult(Get(key));

        public void Set(string key, byte[] value, DistributedCacheEntryOptions options)
        {
            LastOptions = options;
            _entries[key] = value;
        }

        public Task SetAsync(
            string key,
            byte[] value,
            DistributedCacheEntryOptions options,
            CancellationToken token = default
        )
        {
            Set(key, value, options);
            return Task.CompletedTask;
        }

        public void Refresh(string key)
        {
        }

        public Task RefreshAsync(string key, CancellationToken token = default) => Task.CompletedTask;

        public void Remove(string key) => _entries.Remove(key);

        public Task RemoveAsync(string key, CancellationToken token = default)
        {
            Remove(key);
            return Task.CompletedTask;
        }
    }

    private sealed class ThrowingDistributedCache : IDistributedCache
    {
        public byte[]? Get(string key) => throw new InvalidOperationException("Redis is unreachable");

        public Task<byte[]?> GetAsync(string key, CancellationToken token = default) =>
            throw new InvalidOperationException("Redis is unreachable");

        public void Set(string key, byte[] value, DistributedCacheEntryOptions options) =>
            throw new InvalidOperationException("Redis is unreachable");

        public Task SetAsync(
            string key,
            byte[] value,
            DistributedCacheEntryOptions options,
            CancellationToken token = default
        ) => throw new InvalidOperationException("Redis is unreachable");

        public void Refresh(string key) => throw new InvalidOperationException("Redis is unreachable");

        public Task RefreshAsync(string key, CancellationToken token = default) =>
            throw new InvalidOperationException("Redis is unreachable");

        public void Remove(string key) => throw new InvalidOperationException("Redis is unreachable");

        public Task RemoveAsync(string key, CancellationToken token = default) =>
            throw new InvalidOperationException("Redis is unreachable");
    }
}
