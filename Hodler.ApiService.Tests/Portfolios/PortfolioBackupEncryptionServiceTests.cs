using System.Security.Cryptography;
using Hodler.Application.Portfolios.Services;

namespace Hodler.ApiService.Tests.Portfolios;

public class PortfolioBackupEncryptionServiceTests
{
    private readonly PortfolioBackupEncryptionService _sut = new();

    [Fact]
    public void Encrypt_ThenDecrypt_ReturnsOriginalPlainText()
    {
        // Arrange
        const string plainText = """{"version":"1.0","transactions":[]}""";
        const string password = "test-password-123";

        // Act
        var encrypted = _sut.Encrypt(plainText, password);
        var decrypted = _sut.Decrypt(encrypted, password);

        // Assert
        Assert.Equal(plainText, decrypted);
    }

    [Fact]
    public void Encrypt_ProducesBase64EncodedOutput()
    {
        // Arrange
        const string plainText = "test data";
        const string password = "password";

        // Act
        var encrypted = _sut.Encrypt(plainText, password);

        // Assert
        var bytes = Convert.FromBase64String(encrypted); // should not throw
        Assert.True(bytes.Length > 44); // at least salt (16) + nonce (12) + tag (16)
    }

    [Fact]
    public void Encrypt_ProducesDifferentOutputEachTime()
    {
        // Arrange
        const string plainText = "same plain text";
        const string password = "same password";

        // Act
        var encrypted1 = _sut.Encrypt(plainText, password);
        var encrypted2 = _sut.Encrypt(plainText, password);

        // Assert
        Assert.NotEqual(encrypted1, encrypted2); // random salt + nonce/tag makes each encryption unique
    }

    [Fact]
    public void Decrypt_WithWrongPassword_ThrowsCryptographicException()
    {
        // Arrange
        const string plainText = "secret data";
        const string correctPassword = "correct-password";
        const string wrongPassword = "wrong-password";

        var encrypted = _sut.Encrypt(plainText, correctPassword);

        // Act & Assert
        Assert.ThrowsAny<CryptographicException>(() => _sut.Decrypt(encrypted, wrongPassword));
    }

    [Fact]
    public void Decrypt_WithCorruptData_ThrowsCryptographicException()
    {
        // Arrange
        var corruptData = Convert.ToBase64String(new byte[64]); // 64 zeroed bytes

        // Act & Assert
        Assert.ThrowsAny<CryptographicException>(() => _sut.Decrypt(corruptData, "any-password"));
    }

    [Fact]
    public void Decrypt_WithTooShortData_ThrowsCryptographicException()
    {
        // Arrange
        var shortData = Convert.ToBase64String(new byte[8]); // less than salt + nonce + tag

        // Act & Assert
        Assert.Throws<CryptographicException>(() => _sut.Decrypt(shortData, "password"));
    }

    [Fact]
    public void Encrypt_WithNullOrEmptyPlainText_ThrowsArgumentException()
    {
        // Act & Assert
        Assert.Throws<ArgumentException>(() => _sut.Encrypt("", "password"));
        Assert.Throws<ArgumentException>(() => _sut.Encrypt("   ", "password"));
    }

    [Fact]
    public void Encrypt_WithNullOrEmptyPassword_ThrowsArgumentException()
    {
        // Act & Assert
        Assert.Throws<ArgumentException>(() => _sut.Encrypt("data", ""));
        Assert.Throws<ArgumentException>(() => _sut.Encrypt("data", "   "));
    }

    [Fact]
    public void Encrypt_ThenDecrypt_WorksWithUnicodeContent()
    {
        // Arrange
        const string plainText = "Test with unicode: 日本語, émojis 🎉, Arabic: مرحبا";
        const string password = "unicode-password-🔑";

        // Act
        var encrypted = _sut.Encrypt(plainText, password);
        var decrypted = _sut.Decrypt(encrypted, password);

        // Assert
        Assert.Equal(plainText, decrypted);
    }
}
