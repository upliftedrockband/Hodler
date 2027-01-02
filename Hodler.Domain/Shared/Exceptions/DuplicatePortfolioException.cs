namespace Hodler.Domain.Shared.Exceptions;

/// <summary>
/// Thrown by the persistence layer when inserting a new portfolio loses a race to a
/// concurrent request for the same user. Callers load and return the existing portfolio.
/// </summary>
public sealed class DuplicatePortfolioException : Exception
{
    public DuplicatePortfolioException()
        : base("A portfolio already exists for this user.") { }

    public DuplicatePortfolioException(Exception innerException)
        : base("A portfolio already exists for this user.", innerException) { }
}
