using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Shared.Aggregate;

namespace Hodler.Domain.Users.Models;

public class User : AggregateRoot<User>, IUser
{
    public UserId Id { get; }
    public UserSettings UserSettings { get; private set; }
    public IReadOnlyCollection<ApiKey>? ApiKeys { get; private set; }
    public ContactInfo ContactInfo { get; private set; }

    public User(
        UserId userId,
        ContactInfo contactInfo,
        UserSettings? userSettings,
        IReadOnlyCollection<ApiKey>? apiKeys = null
    )
    {
        ArgumentNullException.ThrowIfNull(userId);
        ArgumentNullException.ThrowIfNull(contactInfo);
        Id = userId;
        UserSettings = userSettings ?? UserSettings.Create(userId);
        ApiKeys = apiKeys ?? [];
        ContactInfo = contactInfo;
    }

    public UserId Id { get; }
    public UserSettings UserSettings { get; private set; }
    public IReadOnlyCollection<ApiKey> ApiKeys { get; private set; }

    public bool AddApiKey(ApiKeyName apiKeyName, string value, string? secret)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(value);

        var changed = false;

        if (ApiKeys.Any(x => x.ApiKeyName == apiKeyName && x.Value == value))
        {
            return changed;
        }

        var apiKey = new ApiKey(new ApiKeyId(Guid.NewGuid()), apiKeyName, value, Id, secret);

        ApiKeys = ApiKeys.Append(apiKey).ToList();

        changed = true;
        return changed;
    }
}