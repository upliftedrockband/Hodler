namespace Hodler.Contracts.Users;

public class ProfileResponse
{
    public string UserId { get; set; } = null!;
    public string Email { get; set; } = null!;
    public string DisplayName { get; set; } = null!;
    public string? AvatarBase64 { get; set; }
    public string? AvatarContentType { get; set; }
}
