namespace Hodler.Domain.Users.Models;

public sealed record UserProfile(
    UserId UserId,
    Email Email,
    DisplayName DisplayName,
    byte[]? AvatarBlob,
    string? AvatarContentType
);
