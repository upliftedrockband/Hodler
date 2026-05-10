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
}
