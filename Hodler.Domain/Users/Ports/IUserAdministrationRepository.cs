using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Users.Ports;

/// <summary>
/// Account administration: creating, listing, resetting, promoting and deleting the accounts of
/// an instance. Every method runs inside the caller's command transaction.
/// </summary>
public interface IUserAdministrationRepository
{
    Task<IReadOnlyList<ManagedUser>> ListUsersAsync(CancellationToken cancellationToken);

    /// <summary>Creates an account that must choose a new password at first sign-in.</summary>
    Task<CreatedUser> CreateUserAsync(
        string email,
        string temporaryPassword,
        bool isAdmin,
        CancellationToken cancellationToken
    );

    /// <summary>
    /// Replaces the user's password with a temporary one, requires a change at next sign-in and
    /// revokes existing sessions. Throws <c>UserDoesNotExistFailure</c>.
    /// </summary>
    Task<ManagedUser> ResetPasswordAsync(
        string userId,
        string temporaryPassword,
        CancellationToken cancellationToken
    );

    /// <summary>
    /// Grants or revokes the administrator role. Throws <c>UserDoesNotExistFailure</c> and
    /// <c>LastAdministratorFailure</c> when revoking would leave the instance without one.
    /// </summary>
    Task<ManagedUser> SetAdministratorAsync(
        string userId,
        bool isAdmin,
        CancellationToken cancellationToken
    );

    /// <summary>
    /// Completes the forced password change of a user who signed in with a temporary password:
    /// sets the chosen password, clears the forced-change flag and revokes existing sessions.
    /// </summary>
    Task<ManagedUser> CompletePasswordChangeAsync(
        string userId,
        string newPassword,
        CancellationToken cancellationToken
    );

    /// <summary>
    /// Startup bootstrap: makes sure the administrator role exists and that at least one account
    /// holds it. Existing instances without an administrator promote the oldest active account,
    /// or the account named in <paramref name="bootstrapAdminEmail"/> when one is configured.
    /// Does nothing when an administrator already exists.
    /// </summary>
    Task EnsureAdministratorAsync(string? bootstrapAdminEmail, CancellationToken cancellationToken);
}
