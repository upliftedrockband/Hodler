namespace Hodler.Domain.Users.Models;

// TODO: USE STRONG TYPES AND VALIDATE WITHIN THOSE TYPES. "MAKE THE INVALID INEXPRESSABLE"
public sealed record UserProfile(
    UserId UserId,
    string Email,
    string? DisplayName,
    string? AvatarUrl
);
