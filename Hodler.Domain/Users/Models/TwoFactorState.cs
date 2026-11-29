namespace Hodler.Domain.Users.Models;

/// <summary>
/// The current two-factor authentication state of an account.
/// </summary>
public sealed record TwoFactorState(
    bool TotpEnabled,
    int RecoveryCodesRemaining
)
{
    /// <summary>
    /// The second-factor methods the client can offer. TOTP is always available
    /// while 2FA is enabled; recovery codes are only offered while some remain.
    /// </summary>
    public IReadOnlyCollection<string> Methods
    {
        get
        {
            if (!TotpEnabled)
                return [];

            var methods = new List<string> { "totp" };
            if (RecoveryCodesRemaining > 0)
                methods.Add("recoveryCode");

            return methods;
        }
    }
}
