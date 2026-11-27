using System.Security.Cryptography;
using System.Text;
using Hodler.Domain.Users.Ports;

namespace Hodler.Application.Users.Services;

/// <summary>
/// AES-256-GCM encryption for stored exchange API credentials.
/// </summary>
/// <remarks>
/// The 256-bit key is derived from the deployment secret with HKDF-SHA256, which
/// keeps it independent from the JWT signing key even when the same configured
/// secret is reused. Ciphertext is prefixed with a version marker so plaintext
/// rows written by older versions can be detected and upgraded on the next save.
/// </remarks>
public class ApiKeyEncryptionService : IApiKeyEncryptionService
{
    public const string CiphertextPrefix = "v1:";

    private const int KeySize = 32;
    private const int NonceSize = 12;
    private const int TagSize = 16;
    private const int MinCiphertextLength = NonceSize + TagSize;
    private static readonly byte[] AssociatedData = Encoding.UTF8.GetBytes("hodler:api-key:v1");
    private static readonly byte[] HkdfInfo = Encoding.UTF8.GetBytes("hodler:api-key-encryption:v1");

    private readonly byte[] _key;

    public ApiKeyEncryptionService(string secret)
    {
        if (string.IsNullOrWhiteSpace(secret))
            throw new InvalidOperationException(
                "API key encryption secret is missing. Set 'ApiKeyEncryption__Key' to a random secret of at least 32 characters."
            );

        if (secret.Length < 32)
            throw new InvalidOperationException(
                "API key encryption secret is too short. Use at least 32 characters so the derived AES-256 key is not brute-forceable."
            );

        _key = HKDF.DeriveKey(
            HashAlgorithmName.SHA256,
            Encoding.UTF8.GetBytes(secret),
            KeySize,
            salt: null,
            info: HkdfInfo
        );
    }

    public bool IsEncrypted(string value)
    {
        if (string.IsNullOrEmpty(value) || !value.StartsWith(CiphertextPrefix, StringComparison.Ordinal))
            return false;

        try
        {
            return Convert.FromBase64String(value[CiphertextPrefix.Length..]).Length >= MinCiphertextLength;
        }
        catch (FormatException)
        {
            return false;
        }
    }

    public string Encrypt(string plainText)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(plainText);

        if (IsEncrypted(plainText))
            throw new ArgumentException("The value is already encrypted.", nameof(plainText));

        var nonce = RandomNumberGenerator.GetBytes(NonceSize);
        var plainBytes = Encoding.UTF8.GetBytes(plainText);
        var cipherBytes = new byte[plainBytes.Length];
        var tag = new byte[TagSize];

        using var aes = new AesGcm(_key, TagSize);
        aes.Encrypt(nonce, plainBytes, cipherBytes, tag, AssociatedData);

        var payload = new byte[NonceSize + TagSize + cipherBytes.Length];
        Buffer.BlockCopy(nonce, 0, payload, 0, NonceSize);
        Buffer.BlockCopy(tag, 0, payload, NonceSize, TagSize);
        Buffer.BlockCopy(cipherBytes, 0, payload, NonceSize + TagSize, cipherBytes.Length);

        return CiphertextPrefix + Convert.ToBase64String(payload);
    }

    public string Decrypt(string value)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(value);

        // Legacy rows are stored as plaintext. Return them unchanged so they keep
        // working and are encrypted the next time the user is persisted.
        if (!value.StartsWith(CiphertextPrefix, StringComparison.Ordinal))
            return value;

        if (!IsEncrypted(value))
            throw new CryptographicException("The encrypted API key is malformed.");

        var payload = Convert.FromBase64String(value[CiphertextPrefix.Length..]);
        if (payload.Length < MinCiphertextLength)
            throw new CryptographicException("The encrypted API key is malformed.");

        var nonce = payload.AsSpan(0, NonceSize);
        var tag = payload.AsSpan(NonceSize, TagSize);
        var cipherBytes = payload.AsSpan(NonceSize + TagSize);
        var plainBytes = new byte[cipherBytes.Length];

        using var aes = new AesGcm(_key, TagSize);
        aes.Decrypt(nonce, cipherBytes, tag, plainBytes, AssociatedData);

        return Encoding.UTF8.GetString(plainBytes);
    }
}
