namespace Hodler.Domain.Shared.Exceptions;

/// <summary>
/// Thrown by the persistence layer when an aggregate was changed by another request between
/// loading it and saving it. Callers reload the aggregate, reapply their change and store again.
/// </summary>
public sealed class ConcurrencyConflictException : Exception
{
    public ConcurrencyConflictException()
        : base("The portfolio was modified concurrently.") { }

    public ConcurrencyConflictException(Exception innerException)
        : base("The portfolio was modified concurrently.", innerException) { }
}
