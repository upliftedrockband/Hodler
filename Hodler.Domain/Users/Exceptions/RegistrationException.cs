namespace Hodler.Domain.Users.Exceptions;

/// <summary>
/// Thrown when user registration fails due to validation or identity errors.
/// </summary>
public class RegistrationException(IEnumerable<string> errors) : Exception(string.Join("; ", errors))
{
    public IReadOnlyCollection<string> Errors { get; } = errors.ToList();
}
