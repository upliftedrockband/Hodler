using Hodler.Domain.Shared.Aggregate;
using Hodler.Domain.Shared.Events;
using Hodler.Integration.Repositories;

namespace Hodler.ApiService.Tests.Shared;

public class AggregateRootRepositoryTests
{
    [Fact]
    public async Task StoreAsync_RoutesQueuedEventsToOutboxAndDirectEventsToHandlers()
    {
        var dispatcher = new RecordingDispatcher();
        var queuedStore = new RecordingQueuedDomainEventStore();
        var repository = new TestRepository(dispatcher, queuedStore);
        var aggregate = new TestAggregate();
        aggregate.AddDirectEvent();
        aggregate.AddQueuedEvent();

        await repository.StoreAsync(aggregate);

        Assert.IsType<DirectTestEvent>(Assert.Single(dispatcher.PublishedEvents));
        Assert.IsType<QueuedTestEvent>(Assert.Single(queuedStore.EnqueuedEvents));
        Assert.False(aggregate.DomainEventQueue.TryDequeueDomainEvent(out _));
    }

    private sealed class DirectTestEvent : DomainEventBase;

    private sealed class QueuedTestEvent : DomainEventBase, IQueuedDomainEvent;

    private sealed class TestAggregate : AggregateRoot<TestAggregate>
    {
        public void AddDirectEvent() => EnqueueDomainEvent(new DirectTestEvent());

        public void AddQueuedEvent() => EnqueueDomainEvent(new QueuedTestEvent());
    }

    private sealed class TestRepository(
        IDomainEventDispatcher dispatcher,
        IQueuedDomainEventStore queuedStore
    ) : AggregateRootRepository<TestAggregate>(dispatcher, queuedStore)
    {
        protected override Task SaveChangesAsync(
            TestAggregate aggregateRoot,
            CancellationToken cancellationToken
        ) => Task.CompletedTask;
    }

    private sealed class RecordingDispatcher : IDomainEventDispatcher
    {
        public List<IDomainEvent> PublishedEvents { get; } = [];

        public Task PublishAsync(
            IDomainEvent domainEvent,
            CancellationToken cancellationToken = default
        )
        {
            PublishedEvents.Add(domainEvent);
            return Task.CompletedTask;
        }
    }

    private sealed class RecordingQueuedDomainEventStore : IQueuedDomainEventStore
    {
        public List<IQueuedDomainEvent> EnqueuedEvents { get; } = [];

        public Task EnqueueAsync(
            IQueuedDomainEvent domainEvent,
            CancellationToken cancellationToken = default
        )
        {
            EnqueuedEvents.Add(domainEvent);
            return Task.CompletedTask;
        }
    }
}
