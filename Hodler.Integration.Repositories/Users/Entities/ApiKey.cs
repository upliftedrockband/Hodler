namespace Hodler.Integration.Repositories.Users.Entities;

public class ApiKey : Entity
{
    public Guid ApiKeyId { get; set; }
    public string UserId { get; set; } = null!;
    public string ApiKeyName { get; set; } = null!;
    public string Value { get; set; } = null!;
    public string? Secret { get; set; }

    /// <summary>
    /// Encrypted passphrase/memo for exchanges that require a third credential.
    /// </summary>
    public string? Passphrase { get; set; }
}
