using System.Text;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.ApiService.Tests.Caching;

/// <summary>
/// An <see cref="IDistributedCache"/> backed by a dictionary that remembers the
/// entry options of the last write, so tests can assert on expiry without Redis.
/// </summary>
public sealed class RecordingDistributedCache : IDistributedCache
{
    private readonly Dictionary<string, byte[]> _entries = [];

    public DistributedCacheEntryOptions? LastOptions { get; private set; }

    public int WriteCount { get; private set; }

    public byte[]? Get(string key) =>
        _entries.TryGetValue(key, out var value) ? value : null;

    public Task<byte[]?> GetAsync(string key, CancellationToken token = default) =>
        Task.FromResult(Get(key));

    public void Set(string key, byte[] value, DistributedCacheEntryOptions options)
    {
        LastOptions = options;
        WriteCount++;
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

    public Task RefreshAsync(string key, CancellationToken token = default) =>
        Task.CompletedTask;

    public void Remove(string key) => _entries.Remove(key);

    public Task RemoveAsync(string key, CancellationToken token = default)
    {
        Remove(key);
        return Task.CompletedTask;
    }

    /// <summary>Seeds a string entry directly, as if a previous run had cached it.</summary>
    public void Seed(string key, string value) =>
        _entries[key] = Encoding.UTF8.GetBytes(value);
}
