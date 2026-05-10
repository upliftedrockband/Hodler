namespace Hodler.Domain.Users.Models;

public sealed record UserProfile(
    UserId UserId,
    string Email,
    DisplayName? DisplayName,
    string? AvatarUrl
);
