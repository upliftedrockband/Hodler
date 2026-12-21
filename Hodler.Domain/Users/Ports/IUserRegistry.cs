namespace Hodler.Domain.Users.Ports;

/// <summary>
/// Instance-wide account facts needed to decide whether sign-up is open.
/// </summary>
public interface IUserRegistry
{
    /// <summary>Returns whether at least one account exists on this instance.</summary>
    Task<bool> AnyUserExistsAsync(CancellationToken cancellationToken);

    /// <summary>Returns whether at least one account currently holds the administrator role.</summary>
    Task<bool> AnyAdministratorExistsAsync(CancellationToken cancellationToken);

    /// <summary>Grants the administrator role as part of the current transaction.</summary>
    Task MakeAdministratorAsync(string userId, CancellationToken cancellationToken);

    /// <summary>
    /// Serializes registrations until the current transaction ends, so two simultaneous
    /// "first" sign-ups cannot both observe an empty instance.
    /// </summary>
    Task LockRegistrationAsync(CancellationToken cancellationToken);
}
