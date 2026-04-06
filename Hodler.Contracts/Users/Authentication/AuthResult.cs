namespace Hodler.Contracts.Users.Authentication;

public class AuthResult
{
    public bool Successful { get; set; }
    public string? Error { get; set; }

    /// <summary>
    /// The JWT access token. Populated for mobile clients (X-Client-Type: mobile).
    /// For web clients tokens are delivered via HttpOnly cookies.
    /// </summary>
    public string? AccessToken { get; set; }

    /// <summary>
    /// The refresh token. Populated for mobile clients only.
    /// </summary>
    public string? RefreshToken { get; set; }
}
