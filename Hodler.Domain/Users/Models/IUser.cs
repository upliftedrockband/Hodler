using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Shared.Aggregate;

namespace Hodler.Domain.Users.Models;

public interface IUser : IAggregateRoot<IUser>
{
    UserId Id { get; }
    string? DisplayName { get; }
    UserSettings UserSettings { get; }
    IReadOnlyCollection<ApiKey> ApiKeys { get; }

    void UpdateDisplayName(string? displayName);
    void UpdateAvatarUrl(string? avatarUrl);
    bool AddApiKey(ApiKeyName apiKeyName, string value, string? secret);
}