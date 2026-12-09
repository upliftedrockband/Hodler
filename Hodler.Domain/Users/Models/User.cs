using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Shared.Aggregate;

namespace Hodler.Domain.Users.Models;

public class User : AggregateRoot<User>, IUser
{
    public User(
        UserId userId,
        Email email,
        UserSettings? userSettings = null,
        IReadOnlyCollection<ApiKey>? apiKeys = null,
        DisplayName? displayName = null
    )
    {
        ArgumentNullException.ThrowIfNull(userId);
        ArgumentNullException.ThrowIfNull(email);

        Id = userId;
        Email = email;
        UserSettings = userSettings ?? UserSettings.Create(userId);
        ApiKeys = apiKeys ?? [];
        DisplayName = displayName ?? DisplayName.DefaultFromEmail(email);
    }

    public UserId Id { get; }
    public Email Email { get; }
    public DisplayName DisplayName { get; private set; }
    public UserSettings UserSettings { get; private set; }
    public IReadOnlyCollection<ApiKey> ApiKeys { get; private set; }

    public void UpdateDisplayName(DisplayName displayName)
    {
        ArgumentNullException.ThrowIfNull(displayName);
        DisplayName = displayName;
    }

    public void SetAvatar(byte[]? blob, string? contentType)
    {
        UserSettings = UserSettings.WithAvatar(blob, contentType);
    }

    public void UpdateUserSettings(UserSettings settings)
    {
        UserSettings = settings;
    }

    public bool AddApiKey(ApiKeyName apiKeyName, string value, string? secret, string? passphrase = null)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(value);

        var existing = ApiKeys.FirstOrDefault(x => x.ApiKeyName == apiKeyName);

        if (existing is not null)
        {
            // An exchange has exactly one credential slot. Reconnecting with a
            // rotated key, secret or passphrase must replace the stored one instead
            // of adding a second row that GetApiKeyAsync would then ignore.
            if (existing.Value == value
                && existing.Secret == secret
                && existing.Passphrase == passphrase)
                return false;

            var updated = new ApiKey(existing.ApiKeyId, apiKeyName, value, Id, secret, passphrase);
            ApiKeys = ApiKeys
                .Select(x => x.ApiKeyId == existing.ApiKeyId ? updated : x)
                .ToList();

            return true;
        }

        var apiKey = new ApiKey(new ApiKeyId(Guid.NewGuid()), apiKeyName, value, Id, secret, passphrase);
        ApiKeys = ApiKeys.Append(apiKey).ToList();
        return true;
    }
}
