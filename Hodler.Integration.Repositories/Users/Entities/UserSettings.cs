namespace Hodler.Integration.Repositories.Users.Entities;

public class UserSettings : Entity
{
    public Guid UserSettingsId { get; set; }
    public string UserId { get; set; } = null!;
    public int Theme { get; set; }
    public byte[]? AvatarBlob { get; set; }
    public string? AvatarContentType { get; set; }
    public string Language { get; set; } = "en";
}
