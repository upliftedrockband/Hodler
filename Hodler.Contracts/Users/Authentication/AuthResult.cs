namespace Hodler.Contracts.Users.Authentication;

/// <summary>
/// Returned by authentication endpoints. Errors are communicated via HTTP
/// status codes and response body strings.
/// </summary>
public class AuthResult
{
    /// <summary>"authenticated", "twoFactorRequired" or "passwordChangeRequired".</summary>
    public string? Status { get; set; }

    /// <summary>The JWT access token, when authentication completed.</summary>
    public string? AccessToken { get; set; }

    /// <summary>The refresh token, when authentication completed.</summary>
    public string? RefreshToken { get; set; }

    /// <summary>
    /// A short-lived token that completes the second factor. It is not an
    /// access token and must never be sent as a bearer token.
    /// </summary>
    public string? TwoFactorToken { get; set; }

    /// <summary>The second-factor methods the client may offer.</summary>
    public string[]? TwoFactorMethods { get; set; }

    /// <summary>
    /// Set with status "passwordChangeRequired": a short-lived token for
    /// <c>POST /api/Auth/password/complete</c>. Never accepted as a bearer token.
    /// </summary>
    public string? PasswordChangeToken { get; set; }
}
