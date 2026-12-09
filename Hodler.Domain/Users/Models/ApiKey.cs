using Hodler.Domain.CryptoExchanges.Models;
using ExchangeCatalog = Hodler.Domain.CryptoExchanges.Models.CryptoExchanges;

namespace Hodler.Domain.Users.Models;

public class ApiKey
{
    public ApiKeyId ApiKeyId { get; }
    public UserId UserId { get; }
    public ApiKeyName ApiKeyName { get; }
    public string Value { get; }
    public string? Secret { get; }

    /// <summary>
    /// The third credential some exchanges require in addition to the key and
    /// secret (a passphrase or memo). Null for exchanges that do not use one.
    /// </summary>
    public string? Passphrase { get; }

    private const int VisiblePrefixLength = 2;
    private const int VisibleSuffixLength = 3;
    private const string Mask = "........";

    public ApiKey(
        ApiKeyId apiKeyId,
        ApiKeyName apiKeyName,
        string value,
        UserId userId,
        string? secret = null,
        string? passphrase = null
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
        Passphrase = passphrase;

        EnsureCredentialsMatchExchange();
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

    private void EnsureCredentialsMatchExchange()
    {
        // Unknown credential slots (a value added before the catalog covered every
        // exchange) cannot be validated; keep accepting whatever was stored.
        if (!ExchangeCatalog.TryGetByApiKeyName(ApiKeyName, out var exchange))
            return;

        if (exchange.RequiresSecret && string.IsNullOrWhiteSpace(Secret))
            throw new ArgumentException($"Secret is required for this Api ({ApiKeyName})");

        if (exchange.RequiresPassphrase && string.IsNullOrWhiteSpace(Passphrase))
            throw new ArgumentException($"Passphrase is required for this Api ({ApiKeyName})");
    }

    public override string ToString() => MaskedValue;
}
