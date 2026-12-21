using System.Text.Json;
using Hodler.Domain.Shared.Events;
using Hodler.Integration.Repositories.Outbox.Context;
using Hodler.Integration.Repositories.Outbox.Entities;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.Repositories.Outbox;

internal sealed class OutboxQueuedDomainEventStore(
    OutboxDbContext outboxDbContext,
    OutboxCommitTracker commitTracker,
    ILogger<OutboxQueuedDomainEventStore> logger
) : IQueuedDomainEventStore
{
    public async Task EnqueueAsync(
        IQueuedDomainEvent domainEvent,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(domainEvent);

        var outboxMessage = new OutboxMessage
        {
            Id = Guid.NewGuid(),
            EventType = domainEvent.GetType().AssemblyQualifiedName!,
            Payload = JsonSerializer.Serialize(domainEvent, domainEvent.GetType()),
            OccurredOn = domainEvent.OccuredOn,
            ProcessedOn = null,
            RetryCount = 0,
            CreatedAt = DateTimeOffset.UtcNow,
            CreatedBy = Guid.Empty,
        };

        await outboxDbContext.OutboxMessages.AddAsync(outboxMessage, cancellationToken);

        // SaveChangesAsync executes within the currently active shared transaction.
        // The row becomes visible to the background processor only after commit.
        await outboxDbContext.SaveChangesAsync(cancellationToken);
        commitTracker.MarkPending();

        logger.LogDebug(
            "Persisted outbox message {Id} of type {Type}",
            outboxMessage.Id,
            outboxMessage.EventType
        );
    }
}
