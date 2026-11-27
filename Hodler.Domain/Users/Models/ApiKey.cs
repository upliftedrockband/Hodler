using Hodler.Domain.CryptoExchanges.Models;

namespace Hodler.Domain.Users.Models;

public class ApiKey
{
    public ApiKeyId ApiKeyId { get; }
    public UserId UserId { get; }
    public ApiKeyName ApiKeyName { get; }
    public string Value { get; }
    public string? Secret { get; }

    private const int VisiblePrefixLength = 2;
    private const int VisibleSuffixLength = 3;
    private const string Mask = "........";

    public ApiKey(
        ApiKeyId apiKeyId,
        ApiKeyName apiKeyName,
        string value,
        UserId userId,
        string? secret = null
    )
    {
        ArgumentNullException.ThrowIfNull(apiKeyId);
        ArgumentException.ThrowIfNullOrWhiteSpace(value);
        ArgumentNullException.ThrowIfNull(userId);

        ApiKeyId = apiKeyId;
        ApiKeyName = apiKeyName;
        Value = value;
        UserId = userId;
        Secret = secret;

        EnsureSecretIsPresentWhenRequired();
    }

    /// <summary>
    /// A pseudonymous representation of the API key that is safe to return to a
    /// client: a short prefix, a fixed-width mask and a short suffix. The full
    /// key must never leave the server.
    /// </summary>
    public string MaskedValue
    {
        get
        {
            if (Value.Length <= VisiblePrefixLength + VisibleSuffixLength)
                return new string('.', VisiblePrefixLength + Mask.Length + VisibleSuffixLength);

            return $"{Value[..VisiblePrefixLength]}{Mask}{Value[^VisibleSuffixLength..]}";
        }
    }

    private void EnsureSecretIsPresentWhenRequired()
    {
        var isSecretRequired = ApiKeyName switch
        {
            ApiKeyName.Kraken => true,
            _ => false
        };

        if (isSecretRequired && string.IsNullOrWhiteSpace(Secret))
        {
            throw new ArgumentException($"Secret is required for this Api ({ApiKeyName})");
        }
    }

    public override string ToString() => MaskedValue;
}