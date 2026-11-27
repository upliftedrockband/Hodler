namespace Hodler.Domain.Users.Ports;

/// <summary>
/// Encrypts and decrypts exchange API credentials at rest.
/// Implementations must use authenticated AES-256 encryption and a key that is
/// independent from every other secret in the deployment.
/// </summary>
public interface IApiKeyEncryptionService
{
    /// <summary>
    /// Returns true when the value is ciphertext produced by <see cref="Encrypt"/>.
    /// </summary>
    bool IsEncrypted(string value);

    /// <summary>
    /// Encrypts a plaintext API key or secret. Encrypting an already encrypted
    /// value is a caller error and is rejected.
    /// </summary>
    string Encrypt(string plainText);

    /// <summary>
    /// Decrypts a value produced by <see cref="Encrypt"/>. Values that are not
    /// ciphertext (legacy plaintext rows) are returned unchanged so existing
    /// credentials keep working and are re-encrypted on the next write.
    /// Tampered ciphertext throws <see cref="System.Security.Cryptography.CryptographicException"/>.
    /// </summary>
    string Decrypt(string value);
}
