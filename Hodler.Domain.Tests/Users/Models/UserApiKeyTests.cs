using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Users.Models;

public class UserApiKeyTests
{
    private static User CreateUser() =>
        new(new UserId(Guid.NewGuid()), new Email("holder@example.com"));

    [Fact]
    public void AddApiKey_StoresTheCredential()
    {
        var user = CreateUser();

        var changed = user.AddApiKey(ApiKeyName.Binance, "key", "secret");

        Assert.True(changed);
        var apiKey = Assert.Single(user.ApiKeys);
        Assert.Equal(ApiKeyName.Binance, apiKey.ApiKeyName);
        Assert.Equal("key", apiKey.Value);
        Assert.Equal("secret", apiKey.Secret);
    }

    [Fact]
    public void AddApiKey_IsIdempotentForIdenticalCredentials()
    {
        var user = CreateUser();
        user.AddApiKey(ApiKeyName.Binance, "key", "secret");

        var changed = user.AddApiKey(ApiKeyName.Binance, "key", "secret");

        Assert.False(changed);
        Assert.Single(user.ApiKeys);
    }

    [Fact]
    public void AddApiKey_ReplacesARotatedCredentialForTheSameExchange()
    {
        var user = CreateUser();
        user.AddApiKey(ApiKeyName.Binance, "old-key", "old-secret");
        var originalId = user.ApiKeys.Single().ApiKeyId;

        var changed = user.AddApiKey(ApiKeyName.Binance, "new-key", "new-secret");

        Assert.True(changed);
        var apiKey = Assert.Single(user.ApiKeys);
        Assert.Equal(originalId, apiKey.ApiKeyId);
        Assert.Equal("new-key", apiKey.Value);
        Assert.Equal("new-secret", apiKey.Secret);
    }

    [Fact]
    public void AddApiKey_KeepsCredentialsOfOtherExchanges()
    {
        var user = CreateUser();
        user.AddApiKey(ApiKeyName.Binance, "binance-key", "binance-secret");

        user.AddApiKey(ApiKeyName.Bybit, "bybit-key", "bybit-secret");

        Assert.Equal(2, user.ApiKeys.Count);
        Assert.Contains(user.ApiKeys, key => key.ApiKeyName == ApiKeyName.Binance);
        Assert.Contains(user.ApiKeys, key => key.ApiKeyName == ApiKeyName.Bybit);
    }

    [Fact]
    public void AddApiKey_StoresThePassphraseOfExchangesThatNeedOne()
    {
        var user = CreateUser();

        user.AddApiKey(ApiKeyName.Kucoin, "key", "secret", "memo");

        var apiKey = Assert.Single(user.ApiKeys);
        Assert.Equal("memo", apiKey.Passphrase);
    }
}
