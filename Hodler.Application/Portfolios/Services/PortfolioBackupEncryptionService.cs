using System.Security.Cryptography;
using System.Text;

namespace Hodler.Application.Portfolios.Services;

/// <summary>
/// Provides AES-256-CBC encryption and decryption for portfolio backup data using a password-derived key (PBKDF2).
/// </summary>
public class PortfolioBackupEncryptionService : IPortfolioBackupEncryptionService
{
    private const int SaltSize = 16;
    private const int IvSize = 16;
    private const int KeySize = 32;
    private const int Iterations = 600_000;
    private static readonly HashAlgorithmName HashAlgorithm = HashAlgorithmName.SHA256;

    public string Encrypt(string plainText, string password)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(plainText);
        ArgumentException.ThrowIfNullOrWhiteSpace(password);

        var salt = RandomNumberGenerator.GetBytes(SaltSize);
        var key = DeriveKey(password, salt);

        using var aes = Aes.Create();
        aes.Key = key;
        aes.GenerateIV();

        using var encryptor = aes.CreateEncryptor();
        var plainBytes = Encoding.UTF8.GetBytes(plainText);
        var cipherBytes = encryptor.TransformFinalBlock(plainBytes, 0, plainBytes.Length);

        var result = new byte[SaltSize + IvSize + cipherBytes.Length];
        Buffer.BlockCopy(salt, 0, result, 0, SaltSize);
        Buffer.BlockCopy(aes.IV, 0, result, SaltSize, IvSize);
        Buffer.BlockCopy(cipherBytes, 0, result, SaltSize + IvSize, cipherBytes.Length);

        return Convert.ToBase64String(result);
    }

    public string Decrypt(string encryptedBase64, string password)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(encryptedBase64);
        ArgumentException.ThrowIfNullOrWhiteSpace(password);

        var encryptedBytes = Convert.FromBase64String(encryptedBase64);

        if (encryptedBytes.Length < SaltSize + IvSize)
            throw new CryptographicException("The encrypted data is too short to be valid.");

        var salt = new byte[SaltSize];
        var iv = new byte[IvSize];
        var cipherBytes = new byte[encryptedBytes.Length - SaltSize - IvSize];

        Buffer.BlockCopy(encryptedBytes, 0, salt, 0, SaltSize);
        Buffer.BlockCopy(encryptedBytes, SaltSize, iv, 0, IvSize);
        Buffer.BlockCopy(encryptedBytes, SaltSize + IvSize, cipherBytes, 0, cipherBytes.Length);

        var key = DeriveKey(password, salt);

        using var aes = Aes.Create();
        aes.Key = key;
        aes.IV = iv;

        using var decryptor = aes.CreateDecryptor();
        var plainBytes = decryptor.TransformFinalBlock(cipherBytes, 0, cipherBytes.Length);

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
