using System.Security.Cryptography;
using Hodler.Application.Users.Services;

namespace Hodler.ApiService.Tests.Users.Services;

public class ApiKeyEncryptionServiceTests
{
    private const string Secret = "unit-test-secret-with-at-least-32-characters";

    [Fact]
    public void Encrypt_ThenDecrypt_ReturnsOriginalPlainText()
    {
        var sut = new ApiKeyEncryptionService(Secret);
        const string plainText = "kraken-api-key-value";

        var encrypted = sut.Encrypt(plainText);

        Assert.StartsWith(ApiKeyEncryptionService.CiphertextPrefix, encrypted);
        Assert.NotEqual(plainText, encrypted);
        Assert.Equal(plainText, sut.Decrypt(encrypted));
    }

    [Fact]
    public void Encrypt_ProducesDifferentCiphertextEachTime()
    {
        var sut = new ApiKeyEncryptionService(Secret);

        var first = sut.Encrypt("same-value");
        var second = sut.Encrypt("same-value");

        Assert.NotEqual(first, second);
    }

    [Fact]
    public void Decrypt_WithDifferentSecret_Throws()
    {
        var encrypted = new ApiKeyEncryptionService(Secret).Encrypt("secret-value");
        var other = new ApiKeyEncryptionService("a-different-secret-that-is-long-enough");

        Assert.ThrowsAny<CryptographicException>(() => other.Decrypt(encrypted));
    }

    [Fact]
    public void TryDecrypt_WithMatchingSecret_ReturnsPlainText()
    {
        var sut = new ApiKeyEncryptionService(Secret);
        var encrypted = sut.Encrypt("secret-value");

        var decrypted = sut.TryDecrypt(encrypted, out var plainText);

        Assert.True(decrypted);
        Assert.Equal("secret-value", plainText);
    }

    [Fact]
    public void TryDecrypt_WithDifferentSecret_ReturnsFalseInsteadOfThrowing()
    {
        var encrypted = new ApiKeyEncryptionService(Secret).Encrypt("secret-value");
        var other = new ApiKeyEncryptionService("a-different-secret-that-is-long-enough");

        var decrypted = other.TryDecrypt(encrypted, out var plainText);

        Assert.False(decrypted);
        Assert.Empty(plainText);
    }

    [Fact]
    public void Decrypt_WithTamperedCiphertext_Throws()
    {
        var sut = new ApiKeyEncryptionService(Secret);
        var encrypted = sut.Encrypt("secret-value");

        var payload = Convert.FromBase64String(
            encrypted[ApiKeyEncryptionService.CiphertextPrefix.Length..]);
        payload[^1] ^= 0xFF;
        var tampered = ApiKeyEncryptionService.CiphertextPrefix + Convert.ToBase64String(payload);

        Assert.ThrowsAny<CryptographicException>(() => sut.Decrypt(tampered));
    }

    [Fact]
    public void TryDecrypt_WithTamperedCiphertext_ReturnsFalseInsteadOfThrowing()
    {
        var sut = new ApiKeyEncryptionService(Secret);
        var encrypted = sut.Encrypt("secret-value");

        var payload = Convert.FromBase64String(
            encrypted[ApiKeyEncryptionService.CiphertextPrefix.Length..]);
        payload[^1] ^= 0xFF;
        var tampered = ApiKeyEncryptionService.CiphertextPrefix + Convert.ToBase64String(payload);

        var decrypted = sut.TryDecrypt(tampered, out var plainText);

        Assert.False(decrypted);
        Assert.Empty(plainText);
    }

    [Fact]
    public void Decrypt_ReturnsLegacyPlaintextUnchanged()
    {
        var sut = new ApiKeyEncryptionService(Secret);

        Assert.Equal("legacy-plaintext-key", sut.Decrypt("legacy-plaintext-key"));
        Assert.False(sut.IsEncrypted("legacy-plaintext-key"));
    }

    [Fact]
    public void Encrypt_RejectsAlreadyEncryptedValue()
    {
        var sut = new ApiKeyEncryptionService(Secret);
        var encrypted = sut.Encrypt("value");

        Assert.Throws<ArgumentException>(() => sut.Encrypt(encrypted));
    }

    [Theory]
    [InlineData("")]
    [InlineData("short")]
    public void Constructor_WithMissingOrShortSecret_Throws(string secret)
    {
        Assert.Throws<InvalidOperationException>(() => new ApiKeyEncryptionService(secret));
    }

    [Fact]
    public void Constructor_WithNoUsableSecret_Throws()
    {
        Assert.Throws<InvalidOperationException>(
            () => new ApiKeyEncryptionService(new[] { "", "   " }));
    }

    [Fact]
    public void MultiKey_EncryptsWithFirstSecret()
    {
        const string legacySecret = "legacy-jwt-secret-with-at-least-32-characters";
        const string dedicatedSecret = "dedicated-key-secret-with-at-least-32-characters";

        var sut = new ApiKeyEncryptionService(new[] { legacySecret, dedicatedSecret });
        var encrypted = sut.Encrypt("kraken-api-key");

        // The JWT secret is the primary key, so a service configured with only it
        // (the backward-compatible setup) can read values written by the ring.
        Assert.Equal("kraken-api-key", new ApiKeyEncryptionService(legacySecret).Decrypt(encrypted));
        Assert.ThrowsAny<CryptographicException>(
            () => new ApiKeyEncryptionService(dedicatedSecret).Decrypt(encrypted));
    }

    [Fact]
    public void MultiKey_DecryptsValuesWrittenWithSecondarySecret()
    {
        const string legacySecret = "legacy-jwt-secret-with-at-least-32-characters";
        const string dedicatedSecret = "dedicated-key-secret-with-at-least-32-characters";

        var encrypted = new ApiKeyEncryptionService(dedicatedSecret).Encrypt("kraken-api-key");
        var sut = new ApiKeyEncryptionService(new[] { legacySecret, dedicatedSecret });

        Assert.Equal("kraken-api-key", sut.Decrypt(encrypted));
    }

    [Fact]
    public void MultiKey_IgnoresBlankAndDuplicateSecrets()
    {
        var sut = new ApiKeyEncryptionService(new[] { Secret, "", "   ", Secret });
        var encrypted = sut.Encrypt("value");

        Assert.Equal("value", sut.Decrypt(encrypted));
    }

    [Fact]
    public void TryDecryptWithPrimaryKey_ReturnsFalseForSecondaryAndPlaintext()
    {
        const string legacySecret = "legacy-jwt-secret-with-at-least-32-characters";
        const string dedicatedSecret = "dedicated-key-secret-with-at-least-32-characters";

        var primary = new ApiKeyEncryptionService(new[] { legacySecret, dedicatedSecret });
        var secondaryOnly = new ApiKeyEncryptionService(dedicatedSecret);

        var primaryCipher = primary.Encrypt("primary-value");
        var secondaryCipher = secondaryOnly.Encrypt("secondary-value");

        Assert.True(primary.TryDecryptWithPrimaryKey(primaryCipher, out var primaryPlain));
        Assert.Equal("primary-value", primaryPlain);

        Assert.False(primary.TryDecryptWithPrimaryKey(secondaryCipher, out _));
        Assert.False(primary.TryDecryptWithPrimaryKey("legacy-plaintext", out _));
    }
}
