namespace Hodler.Domain.Users.Models;

/// <summary>
/// The result of a login attempt. Either tokens are issued immediately, or a
/// short-lived challenge token is returned and the client must complete the
/// second factor.
/// </summary>
public sealed record LoginResult(
    AuthTokens? Tokens,
    string? TwoFactorChallengeToken,
    IReadOnlyCollection<string> Methods,
    string? PasswordChangeToken = null
)
{
    public bool RequiresTwoFactor => TwoFactorChallengeToken is not null;

    public bool RequiresPasswordChange => PasswordChangeToken is not null;

    public static LoginResult Authenticated(AuthTokens tokens) =>
        new(tokens, null, []);

    public static LoginResult TwoFactorRequired(
        string challengeToken,
        IReadOnlyCollection<string> methods
    ) => new(null, challengeToken, methods);

    /// <summary>
    /// The password was correct but belongs to an account created or reset by an administrator;
    /// only a password change may follow.
    /// </summary>
    public static LoginResult PasswordChangeRequired(string passwordChangeToken) =>
        new(null, null, [], passwordChangeToken);
}
