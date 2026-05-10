namespace Hodler.Contracts.Users;

public class ProfileResponse
{
    public string UserId { get; set; }
    public string Email { get; set; }
    public string DisplayName { get; set; }
    public string? AvatarBase64 { get; set; }
    public string? AvatarContentType { get; set; }
}
