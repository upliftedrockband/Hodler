namespace Hodler.Contracts.Users.Authentication;

/// <summary>
/// Returned on successful authentication.
/// Errors are communicated via HTTP status codes and response body strings.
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