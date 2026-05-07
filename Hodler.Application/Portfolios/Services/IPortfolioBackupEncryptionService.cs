namespace Hodler.Application.Portfolios.Services;

public interface IPortfolioBackupEncryptionService
{
    /// <summary>
    /// Encrypts the given plain-text JSON using AES-256-GCM with a PBKDF2-SHA256-derived key.
    /// Returns a Base64-encoded string of: salt (16 bytes) + nonce (12 bytes) + tag (16 bytes) + ciphertext.
    /// </summary>
    string Encrypt(string plainText, string password);

    /// <summary>
    /// Decrypts the Base64-encoded AES-256-GCM payload using the provided password.
    /// Throws <see cref="System.Security.Cryptography.CryptographicException"/> if the key is wrong or data is corrupt.
    /// </summary>
    string Decrypt(string encryptedBase64, string password);
}
