namespace Hodler.Domain.Shared.Events;

/// <summary>
/// Persists queued domain events to the transactional outbox.
/// </summary>
public interface IQueuedDomainEventStore
{
    Task EnqueueAsync(
        IQueuedDomainEvent domainEvent,
        CancellationToken cancellationToken = default
    );
}
