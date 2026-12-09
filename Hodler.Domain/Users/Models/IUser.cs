using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Shared.Aggregate;

namespace Hodler.Domain.Users.Models;

public interface IUser : IAggregateRoot<IUser>
{
    UserId Id { get; }
    Email Email { get; }
    DisplayName DisplayName { get; }
    UserSettings UserSettings { get; }
    IReadOnlyCollection<ApiKey> ApiKeys { get; }

    void UpdateDisplayName(DisplayName displayName);
    void SetAvatar(byte[]? blob, string? contentType);
    void UpdateUserSettings(UserSettings settings);
    bool AddApiKey(ApiKeyName apiKeyName, string value, string? secret, string? passphrase = null);
}
