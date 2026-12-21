using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Users.Ports;

/// <summary>
/// Port for auth-specific user operations that delegate to the identity infrastructure.
/// </summary>
public interface IUserAuthRepository
{
    /// <summary>Creates a new user. Throws <see cref="Exceptions.RegistrationException"/> on failure.</summary>
    Task<AuthUserData> RegisterAsync(string email, string password, CancellationToken cancellationToken);

    /// <summary>Validates credentials. Returns null when the email/password is incorrect.</summary>
    Task<AuthUserData?> ValidateCredentialsAsync(string email, string password, CancellationToken cancellationToken);

    /// <summary>Checks a known user's password. Used before destructive self-service actions.</summary>
    Task<bool> CheckPasswordAsync(string userId, string password, CancellationToken cancellationToken);

    /// <summary>Verifies an authenticator code or a single-use recovery code.</summary>
    Task<bool> VerifySecondFactorAsync(string userId, string code, CancellationToken cancellationToken);

    /// <summary>Finds a user by their identity ID. Returns null when not found.</summary>
    Task<AuthUserData?> FindByIdAsync(string userId, CancellationToken cancellationToken);

    /// <summary>Returns the roles assigned to the user.</summary>
    Task<IReadOnlyCollection<string>> GetRolesAsync(string userId, CancellationToken cancellationToken);

    /// <summary>Persists the hashed refresh token and its expiry. Pass null values to revoke the token.</summary>
    Task UpdateRefreshTokenAsync(
        string userId,
        string? tokenHash,
        DateTimeOffset? expiry,
        CancellationToken cancellationToken
    );

    /// <summary>Changes the user's password. Throws <see cref="Exceptions.AuthenticationException"/> on failure.</summary>
    Task ChangePasswordAsync(
        string userId,
        string currentPassword,
        string newPassword,
        CancellationToken cancellationToken
    );

    /// <summary>Returns whether TOTP is enabled and how many recovery codes remain.</summary>
    Task<TwoFactorState> GetTwoFactorStateAsync(string userId, CancellationToken cancellationToken);

    /// <summary>Creates or returns the authenticator key and its otpauth URI without enabling 2FA.</summary>
    Task<TotpSetup> BeginTotpSetupAsync(string userId, CancellationToken cancellationToken);

    /// <summary>Verifies the code, enables 2FA, and returns the new recovery codes.</summary>
    Task<IReadOnlyCollection<string>> EnableTotpAsync(
        string userId,
        string code,
        CancellationToken cancellationToken
    );

    /// <summary>Verifies the password and a current code, then disables 2FA and resets the key.</summary>
    Task DisableTwoFactorAsync(
        string userId,
        string password,
        string code,
        CancellationToken cancellationToken
    );

    /// <summary>Verifies a current code and replaces the recovery codes.</summary>
    Task<IReadOnlyCollection<string>> RegenerateRecoveryCodesAsync(
        string userId,
        string code,
        CancellationToken cancellationToken
    );

    /// <summary>Verifies a TOTP code.</summary>
    Task<bool> VerifyTotpAsync(string userId, string code, CancellationToken cancellationToken);

    /// <summary>Redeems a single-use recovery code.</summary>
    Task<bool> RedeemRecoveryCodeAsync(string userId, string code, CancellationToken cancellationToken);
}
