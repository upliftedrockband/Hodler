using System.Text.Json;
using Hodler.Domain.Shared.Events;
using Hodler.Integration.Repositories.Outbox.Entities;
using Hodler.Integration.Repositories.Portfolios.Context;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.Repositories.Outbox;

internal sealed class OutboxDomainEventDispatcher : IDomainEventDispatcher
{
    private readonly ILogger<OutboxDomainEventDispatcher> _logger;
    private readonly PortfolioDbContext _portfolioDbContext;
    private readonly IServiceProvider _serviceProvider;

    public OutboxDomainEventDispatcher(
        IServiceProvider serviceProvider,
        PortfolioDbContext portfolioDbContext,
        ILogger<OutboxDomainEventDispatcher> logger
    )
    {
        _serviceProvider = serviceProvider;
        _portfolioDbContext = portfolioDbContext;
        _logger = logger;
    }

    public async Task PublishAsync(IDomainEvent domainEvent, CancellationToken cancellationToken = default)
    {
        // 1. Stage outbox message — will be committed atomically with the aggregate in CommitAsync
        await StageToOutboxAsync(domainEvent, cancellationToken);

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

    private async Task StageToOutboxAsync(IDomainEvent domainEvent, CancellationToken cancellationToken)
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

        await _portfolioDbContext.OutboxMessages.AddAsync(outboxMessage, cancellationToken);

        _logger.LogDebug("Staged outbox message {Id} of type {Type}", outboxMessage.Id, outboxMessage.EventType);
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
                // Don't rethrow — the outbox message is already staged for retry
            }
        }
    }
}