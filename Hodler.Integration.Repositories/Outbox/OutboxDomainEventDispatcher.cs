using System.Text.Json;
using Hodler.Domain.Shared.Events;
using Hodler.Integration.Repositories.Outbox.Context;
using Hodler.Integration.Repositories.Outbox.Entities;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.Repositories.Outbox;

internal sealed class OutboxDomainEventDispatcher : IDomainEventDispatcher
{
    private readonly ILogger<OutboxDomainEventDispatcher> _logger;
    private readonly OutboxDbContext _outboxDbContext;
    private readonly IServiceProvider _serviceProvider;

    public OutboxDomainEventDispatcher(
        IServiceProvider serviceProvider,
        OutboxDbContext outboxDbContext,
        ILogger<OutboxDomainEventDispatcher> logger
    )
    {
        _serviceProvider = serviceProvider;
        _outboxDbContext = outboxDbContext;
        _logger = logger;
    }

    public async Task PublishAsync(IDomainEvent domainEvent, CancellationToken cancellationToken = default)
    {
        // 1. Persist to outbox atomically within the active command transaction
        await PersistToOutboxAsync(domainEvent, cancellationToken);

        // 2. Dispatch to in-process handlers (best-effort, outbox is the safety net)
        await DispatchToHandlersAsync(domainEvent, cancellationToken);
    }

    public async Task PublishEventsOfAsync(DomainEventQueue queue, CancellationToken cancellationToken = default)
    {
        while (queue.TryDequeueDomainEvent(out var domainEvent))
        {
            if (domainEvent != null)
                await PublishAsync(domainEvent, cancellationToken);
        }
    }

    private async Task PersistToOutboxAsync(IDomainEvent domainEvent, CancellationToken cancellationToken)
    {
        var outboxMessage = new OutboxMessage
        {
            Id = Guid.NewGuid(),
            EventType = domainEvent.GetType().AssemblyQualifiedName!,
            Payload = JsonSerializer.Serialize(domainEvent, domainEvent.GetType()),
            OccurredOn = domainEvent.OccuredOn,
            ProcessedOn = null,
            RetryCount = 0,
            CreatedAt = DateTimeOffset.UtcNow,
            CreatedBy = Guid.Empty
        };

        await _outboxDbContext.OutboxMessages.AddAsync(outboxMessage, cancellationToken);

        // SaveChangesAsync executes the INSERT within the currently active shared transaction
        // (enlisted via UseTransactionAsync). The data is not visible until the command handler
        // commits the transaction via ITransactionScope.CommitAsync.
        await _outboxDbContext.SaveChangesAsync(cancellationToken);

        _logger.LogDebug("Persisted outbox message {Id} of type {Type}", outboxMessage.Id, outboxMessage.EventType);
    }

    private async Task DispatchToHandlersAsync(IDomainEvent domainEvent, CancellationToken cancellationToken)
    {
        var domainEventType = domainEvent.GetType();
        var handlerType = typeof(IDomainEventHandler<>).MakeGenericType(domainEventType);
        var handlers = _serviceProvider.GetServices(handlerType);

        foreach (var handler in handlers)
        {
            cancellationToken.ThrowIfCancellationRequested();

            if (handler is null)
                continue;

            try
            {
                var method = handlerType.GetMethod("HandleAsync");

                if (method is null)
                    throw new InvalidOperationException($"HandleAsync not found on {handlerType.Name}");

                if (method.Invoke(handler, [domainEvent, cancellationToken]) is not Task task)
                    throw new InvalidOperationException("HandleAsync returned null");

                await task;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex,
                    "In-process handler {HandlerType} failed for {EventType}. Outbox will retry.",
                    handler.GetType().Name, domainEventType.Name);
                // Don't rethrow — the outbox message is already persisted for retry
            }
        }
    }
}