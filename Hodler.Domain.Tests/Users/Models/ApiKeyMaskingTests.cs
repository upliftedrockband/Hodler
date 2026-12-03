using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Users.Models;

public class ApiKeyMaskingTests
{
    private static ApiKey Create(string value) =>
        new(
            new ApiKeyId(Guid.NewGuid()),
            ApiKeyName.Kraken,
            value,
            new UserId(Guid.NewGuid()),
            "secret"
        );

    [Fact]
    public void MaskedValue_KeepsOnlyPrefixAndSuffix()
    {
        var apiKey = Create("kr1234567890abc51d");

        Assert.Equal("kr........51d", apiKey.MaskedValue);
    }

    [Fact]
    public void MaskedValue_DoesNotContainTheFullKey()
    {
        const string value = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        var masked = Create(value).MaskedValue;

        Assert.DoesNotContain(value, masked);
        Assert.Contains("........", masked);
    }

    [Fact]
    public void MaskedValue_MasksShortValuesCompletely()
    {
        var masked = Create("abc").MaskedValue;

        Assert.Equal(new string('.', 2 + 8 + 3), masked);
    }

    [Fact]
    public void ToString_DoesNotExposeTheRawKey()
    {
        var apiKey = Create("kr1234567890abc51d");

        Assert.Equal(apiKey.MaskedValue, apiKey.ToString());
        Assert.DoesNotContain("1234567890", apiKey.ToString());
    }
}
