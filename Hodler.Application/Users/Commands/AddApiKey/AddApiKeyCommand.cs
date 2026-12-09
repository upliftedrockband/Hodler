using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.AddApiKey;

public class AddApiKeyCommand : IRequest<bool>
{
    public ApiKeyName ApiKeyName { get; }
    public string Value { get; }
    public UserId UserId { get; }
    public string? Secret { get; }
    public string? Passphrase { get; }

    public AddApiKeyCommand(
        ApiKeyName apiKeyName,
        string value,
        UserId userId,
        string? secret,
        string? passphrase = null
    )
    {
        ArgumentException.ThrowIfNullOrEmpty(value);
        ArgumentNullException.ThrowIfNull(userId);

        ApiKeyName = apiKeyName;
        Value = value;
        UserId = userId;
        Secret = secret;
        Passphrase = passphrase;
    }
}
