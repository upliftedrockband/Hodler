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
}
