using System.Security.Cryptography;
using System.Text;

namespace Hodler.Application.Portfolios.Services;

/// <summary>
/// Provides AES-256-GCM authenticated encryption and decryption for portfolio backup data
/// using a password-derived key (PBKDF2-SHA256).
/// </summary>
public class PortfolioBackupEncryptionService : IPortfolioBackupEncryptionService
{
    private const int SaltSize = 16;
    private const int NonceSize = 12;
    private const int TagSize = 16;
    private const int KeySize = 32;
    private const int Iterations = 600_000;
    private const int MinEncryptedLength = SaltSize + NonceSize + TagSize;
    private static readonly HashAlgorithmName HashAlgorithm = HashAlgorithmName.SHA256;

    public string Encrypt(string plainText, string password)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(plainText);
        ArgumentException.ThrowIfNullOrWhiteSpace(password);

        var salt = RandomNumberGenerator.GetBytes(SaltSize);
        var nonce = RandomNumberGenerator.GetBytes(NonceSize);
        var key = DeriveKey(password, salt);

        var plainBytes = Encoding.UTF8.GetBytes(plainText);
        var cipherBytes = new byte[plainBytes.Length];
        var tag = new byte[TagSize];

        using var aes = new AesGcm(key, TagSize);
        aes.Encrypt(nonce, plainBytes, cipherBytes, tag);

        var result = new byte[SaltSize + NonceSize + TagSize + cipherBytes.Length];
        Buffer.BlockCopy(salt, 0, result, 0, SaltSize);
        Buffer.BlockCopy(nonce, 0, result, SaltSize, NonceSize);
        Buffer.BlockCopy(tag, 0, result, SaltSize + NonceSize, TagSize);
        Buffer.BlockCopy(cipherBytes, 0, result, SaltSize + NonceSize + TagSize, cipherBytes.Length);

        return Convert.ToBase64String(result);
    }

    public string Decrypt(string encryptedBase64, string password)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(encryptedBase64);
        ArgumentException.ThrowIfNullOrWhiteSpace(password);

        var encryptedBytes = Convert.FromBase64String(encryptedBase64);

        if (encryptedBytes.Length < MinEncryptedLength)
            throw new CryptographicException("The encrypted data is too short to be valid.");

        var salt = new byte[SaltSize];
        var nonce = new byte[NonceSize];
        var tag = new byte[TagSize];
        var cipherBytes = new byte[encryptedBytes.Length - SaltSize - NonceSize - TagSize];

        Buffer.BlockCopy(encryptedBytes, 0, salt, 0, SaltSize);
        Buffer.BlockCopy(encryptedBytes, SaltSize, nonce, 0, NonceSize);
        Buffer.BlockCopy(encryptedBytes, SaltSize + NonceSize, tag, 0, TagSize);
        Buffer.BlockCopy(encryptedBytes, SaltSize + NonceSize + TagSize, cipherBytes, 0, cipherBytes.Length);

        var key = DeriveKey(password, salt);
        var plainBytes = new byte[cipherBytes.Length];

        using var aes = new AesGcm(key, TagSize);
        aes.Decrypt(nonce, cipherBytes, tag, plainBytes); // throws AuthenticationTagMismatchException on wrong key/tampered data

        return Encoding.UTF8.GetString(plainBytes);
    }

    private static byte[] DeriveKey(string password, byte[] salt)
    {
        return Rfc2898DeriveBytes.Pbkdf2(
            Encoding.UTF8.GetBytes(password),
            salt,
            Iterations,
            HashAlgorithm,
            KeySize
        );
    }
}
