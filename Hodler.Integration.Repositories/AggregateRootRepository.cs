using Hodler.Domain.Shared.Aggregate;
using Hodler.Domain.Shared.Events;

namespace Hodler.Integration.Repositories;

public abstract class AggregateRootRepository<TAggregateRoot>
    where TAggregateRoot : IAggregateRoot<TAggregateRoot>
{
    private readonly IDomainEventDispatcher _domainEventDispatcher;
    private readonly IQueuedDomainEventStore _queuedDomainEventStore;

    protected AggregateRootRepository(
        IDomainEventDispatcher domainEventDispatcher,
        IQueuedDomainEventStore queuedDomainEventStore
    )
    {
        _domainEventDispatcher = domainEventDispatcher;
        _queuedDomainEventStore = queuedDomainEventStore;
    }

    public async Task StoreAsync(
        TAggregateRoot aggregateRoot,
        CancellationToken cancellationToken = default
    )
    {
        aggregateRoot.OnBeforeStore();
        await SaveChangesAsync(aggregateRoot, cancellationToken);

        while (aggregateRoot.DomainEventQueue.TryDequeueDomainEvent(out var domainEvent))
        {
            if (domainEvent is null)
                continue;

            if (domainEvent is IQueuedDomainEvent queuedEvent)
            {
                await _queuedDomainEventStore.EnqueueAsync(queuedEvent, cancellationToken);
                continue;
            }

            await _domainEventDispatcher.PublishAsync(domainEvent, cancellationToken);
        }

        aggregateRoot.OnAfterStore();
    }

    protected abstract Task SaveChangesAsync(
        TAggregateRoot aggregateRoot,
        CancellationToken cancellationToken
    );
}
