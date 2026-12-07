using Hodler.ApiService.Tests.Caching;
using Hodler.ApiService.Users.Services;
using Hodler.Application.Auth;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Tests.Users;

public class RedisLoginAttemptLimiterTests
{
    private static RedisLoginAttemptLimiter CreateSut(
        RecordingDistributedCache cache,
        int maxFailedAttempts = 5,
        int lockoutMinutes = 15
    ) => new(
        cache,
        Options.Create(new LoginAttemptSettings
        {
            MaxFailedAttempts = maxFailedAttempts,
            LockoutMinutes = lockoutMinutes,
        }),
        NullLogger<RedisLoginAttemptLimiter>.Instance
    );

    [Fact]
    public async Task IsLockedOutAsync_BeforeAnyFailure_ReturnsFalse()
    {
        var sut = CreateSut(new RecordingDistributedCache());

        Assert.False(await sut.IsLockedOutAsync("user@example.com"));
    }

    [Fact]
    public async Task RegisterFailureAsync_ReachesTheLimit_MakesTheAccountLocked()
    {
        var cache = new RecordingDistributedCache();
        var sut = CreateSut(cache, maxFailedAttempts: 3);

        await sut.RegisterFailureAsync("user@example.com");
        await sut.RegisterFailureAsync("user@example.com");

        Assert.False(await sut.IsLockedOutAsync("user@example.com"));

        await sut.RegisterFailureAsync("user@example.com");

        Assert.True(await sut.IsLockedOutAsync("user@example.com"));
    }

    [Fact]
    public async Task RegisterFailureAsync_WritesAnAbsoluteExpiry()
    {
        var cache = new RecordingDistributedCache();
        var sut = CreateSut(cache, lockoutMinutes: 30);

        await sut.RegisterFailureAsync("user@example.com");

        Assert.NotNull(cache.LastOptions);
        Assert.Equal(
            TimeSpan.FromMinutes(30),
            cache.LastOptions!.AbsoluteExpirationRelativeToNow
        );
    }

    [Fact]
    public async Task IsLockedOutAsync_IsCaseAndWhitespaceInsensitive()
    {
        var cache = new RecordingDistributedCache();
        var sut = CreateSut(cache, maxFailedAttempts: 1);

        await sut.RegisterFailureAsync(" User@Example.com ");

        Assert.True(await sut.IsLockedOutAsync("user@example.com"));
    }

    [Fact]
    public async Task RegisterFailureAsync_KeepsSeparateCountersPerAccount()
    {
        var cache = new RecordingDistributedCache();
        var sut = CreateSut(cache, maxFailedAttempts: 1);

        await sut.RegisterFailureAsync("first@example.com");

        Assert.True(await sut.IsLockedOutAsync("first@example.com"));
        Assert.False(await sut.IsLockedOutAsync("second@example.com"));
    }

    [Fact]
    public async Task ResetAsync_ClearsTheCounter()
    {
        var cache = new RecordingDistributedCache();
        var sut = CreateSut(cache, maxFailedAttempts: 1);

        await sut.RegisterFailureAsync("user@example.com");
        Assert.True(await sut.IsLockedOutAsync("user@example.com"));

        await sut.ResetAsync("user@example.com");

        Assert.False(await sut.IsLockedOutAsync("user@example.com"));
    }

    [Fact]
    public async Task Lockout_IsDisabledWhenTheLimitIsZero()
    {
        var cache = new RecordingDistributedCache();
        var sut = CreateSut(cache, maxFailedAttempts: 0);

        await sut.RegisterFailureAsync("user@example.com");

        Assert.False(await sut.IsLockedOutAsync("user@example.com"));
        Assert.Equal(0, cache.WriteCount);
    }
}
