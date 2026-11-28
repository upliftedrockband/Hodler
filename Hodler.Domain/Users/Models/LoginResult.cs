namespace Hodler.Domain.Users.Models;

/// <summary>
/// The result of a login attempt. Either tokens are issued immediately, or a
/// short-lived challenge token is returned and the client must complete the
/// second factor.
/// </summary>
public sealed record LoginResult(
    AuthTokens? Tokens,
    string? TwoFactorChallengeToken,
    IReadOnlyCollection<string> Methods
)
{
    public bool RequiresTwoFactor => TwoFactorChallengeToken is not null;

    public static LoginResult Authenticated(AuthTokens tokens) =>
        new(tokens, null, []);

    public static LoginResult TwoFactorRequired(
        string challengeToken,
        IReadOnlyCollection<string> methods
    ) => new(null, challengeToken, methods);
}
