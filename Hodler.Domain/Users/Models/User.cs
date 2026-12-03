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

    public bool AddApiKey(ApiKeyName apiKeyName, string value, string? secret)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(value);

        var changed = false;

        if (ApiKeys.Any(x => x.ApiKeyName == apiKeyName && x.Value == value))
            return changed;

        var apiKey = new ApiKey(new ApiKeyId(Guid.NewGuid()), apiKeyName, value, Id, secret);
        ApiKeys = ApiKeys.Append(apiKey).ToList();
        changed = true;
        return changed;
    }
}
