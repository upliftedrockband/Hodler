namespace Hodler.Domain.Shared.Events;

/// <summary>
/// Marks a domain event that must be persisted to the outbox and handled later by
/// <c>OutboxMessageProcessor</c> instead of being dispatched inside the request.
/// </summary>
public interface IQueuedDomainEvent : IDomainEvent;
