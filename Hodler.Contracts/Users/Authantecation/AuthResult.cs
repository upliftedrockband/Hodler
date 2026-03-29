namespace Hodler.Contracts.Users.Authantecation;

public class AuthResult
{
    public required string UserName { get; init; }
    public required string Email { get; init; }
    public required string UserId { get; init; }
    public required string Token { get; init; }
    public required string RefreshToken { get; init; }
    public required int TokenExpiresInByMinutes { get; init; }
    public required int RefreshTokenExpiresInByDays { get; init; }
}