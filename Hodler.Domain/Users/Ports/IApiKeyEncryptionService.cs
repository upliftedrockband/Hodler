namespace Hodler.Domain.Users.Ports;

/// <summary>
/// Encrypts and decrypts exchange API credentials at rest.
/// Implementations must use authenticated AES-256 encryption and derive their
/// key from the deployment secret with a domain-separated KDF.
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

    /// <summary>
    /// Non-throwing form of <see cref="Decrypt"/>. Returns false when the value
    /// cannot be authenticated, which happens when it was written with a
    /// different encryption secret or has been corrupted. Callers can then treat
    /// the credential as missing instead of failing the whole request.
    /// </summary>
    bool TryDecrypt(string value, out string plainText);

    /// <summary>
    /// Decrypts using only the primary key, ignoring any legacy fallback keys.
    /// Returns false when the value is not ciphertext or was written with another
    /// key. The startup upgrade uses it to detect values that still need to be
    /// re-encrypted with the primary key.
    /// </summary>
    bool TryDecryptWithPrimaryKey(string value, out string plainText);
}
