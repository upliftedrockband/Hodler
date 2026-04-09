namespace Hodler.Contracts.Users.Authentication;

/// <summary>
/// Returned on successful authentication.
/// Errors are communicated via HTTP status codes and response body strings.
/// For mobile clients (<c>X-Client-Type: mobile</c>) both tokens are included.
/// For web clients tokens are delivered via HttpOnly cookies.
/// </summary>
public class AuthResult
{
    /// <summary>
    /// The JWT access token. Populated for mobile clients only.
    /// </summary>
    public string? AccessToken { get; set; }

    /// <summary>
    /// The refresh token. Populated for mobile clients only.
    /// </summary>
    public string? RefreshToken { get; set; }
}
