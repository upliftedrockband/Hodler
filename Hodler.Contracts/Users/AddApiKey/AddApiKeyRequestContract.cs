namespace Hodler.Contracts.Users.AddApiKey;

public class AddApiKeyRequestContract
{
    public string ApiKeyValue { get; set; } = null!;
    public string ApiKeyName { get; set; } = null!;
    public string? Secret { get; set; }

    /// <summary>
    /// The passphrase or memo some exchanges require as a third credential.
    /// </summary>
    public string? Passphrase { get; set; }
}
