using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Shared.Aggregate;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Users.Models;

public interface IUser : IAggregateRoot<IUser>
{
    UserId Id { get; }
    UserSettings UserSettings { get; }
    IReadOnlyCollection<ApiKey> ApiKeys { get; }

    bool AddApiKey(ApiKeyName apiKeyName, string value, string? secret);
}