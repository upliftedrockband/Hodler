namespace Hodler.Domain.Users.Ports;

/// <summary>
/// Permanently deletes an account and every piece of data that belongs to it.
/// </summary>
public interface IUserDeletionService
{
    Task DeleteUserAsync(string userId, CancellationToken cancellationToken);
}
