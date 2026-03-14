using Hodler.Domain.Shared.Aggregate;
using Hodler.Domain.Shared.Events;

namespace Hodler.Integration.Repositories;

public abstract class AggregateRootRepository<TAggregateRoot>
    where TAggregateRoot : IAggregateRoot<TAggregateRoot>
{
    private readonly IDomainEventDispatcher _domainEventDispatcher;

    protected AggregateRootRepository(IDomainEventDispatcher domainEventDispatcher)
    {
        _domainEventDispatcher = domainEventDispatcher;
    }

    public async Task StoreAsync(TAggregateRoot aggregateRoot, CancellationToken cancellationToken = default)
    {
        aggregateRoot.OnBeforeStore();
        await SaveChangesAsync(aggregateRoot, cancellationToken);
        await _domainEventDispatcher.PublishEventsOfAsync(aggregateRoot.DomainEventQueue, cancellationToken);
        await CommitAsync(cancellationToken);
        aggregateRoot.OnAfterStore();
    }

    protected abstract Task SaveChangesAsync(TAggregateRoot aggregateRoot, CancellationToken cancellationToken);

    protected abstract Task CommitAsync(CancellationToken cancellationToken);
}