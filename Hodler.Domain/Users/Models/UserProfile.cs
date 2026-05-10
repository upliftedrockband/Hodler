namespace Hodler.Domain.Users.Models;

public sealed record UserProfile(
    UserId UserId,
    string Email,
    string? DisplayName,
    string? AvatarUrl
);
