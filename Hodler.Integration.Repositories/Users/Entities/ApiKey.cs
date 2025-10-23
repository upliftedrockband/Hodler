namespace Hodler.Integration.Repositories.Users.Entities;

public class ApiKey : Entity
{
    public Guid ApiKeyId { get; set; }
    public string UserId { get; set; }
    public string ApiKeyName { get; set; }
    public string Value { get; set; }
    public string? Secret { get; set; }
}