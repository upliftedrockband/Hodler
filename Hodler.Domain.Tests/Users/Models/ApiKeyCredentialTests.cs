using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Users.Models;

public class ApiKeyCredentialTests
{
    private static ApiKey Create(
        ApiKeyName apiKeyName,
        string value = "key",
        string? secret = "secret",
        string? passphrase = null
    ) =>
        new(
            new ApiKeyId(Guid.NewGuid()),
            apiKeyName,
            value,
            new UserId(Guid.NewGuid()),
            secret,
            passphrase
        );

    [Fact]
    public void ApiKey_RequiresAPassphraseWhenTheExchangeDoes()
    {
        var failure = Assert.Throws<ArgumentException>(() => Create(ApiKeyName.Kucoin));

        Assert.Contains("Passphrase", failure.Message);
    }

    [Fact]
    public void ApiKey_AcceptsAPassphraseWhenTheExchangeDoes()
    {
        var apiKey = Create(ApiKeyName.Kucoin, passphrase: "memo");

        Assert.Equal("memo", apiKey.Passphrase);
    }

    [Fact]
    public void ApiKey_RequiresASecretForEveryExchangeThatUsesOne()
    {
        var failure = Assert.Throws<ArgumentException>(() =>
            Create(ApiKeyName.Binance, secret: null)
        );

        Assert.Contains("Secret", failure.Message);
    }

    [Fact]
    public void ApiKey_DoesNotRequireASecretForBitPanda()
    {
        var apiKey = Create(ApiKeyName.BitPanda, secret: null);

        Assert.Null(apiKey.Secret);
    }

    [Fact]
    public void ApiKey_DoesNotRequireAPassphraseForAnExchangeThatDoesNotUseOne()
    {
        var apiKey = Create(ApiKeyName.Toobit);

        Assert.Null(apiKey.Passphrase);
    }
}
