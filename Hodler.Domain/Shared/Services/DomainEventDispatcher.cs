using Hodler.Domain.Shared.Events;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Domain.Shared.Services;

internal sealed class DomainEventDispatcher : IDomainEventDispatcher
{
    private readonly IServiceProvider _serviceProvider;

    public DomainEventDispatcher(IServiceProvider serviceProvider)
    {
        _serviceProvider = serviceProvider;
    }

    public async Task PublishAsync(IDomainEvent domainEvent, CancellationToken cancellationToken = default)
    {
        var domainEventType = domainEvent.GetType();
        var handlerType = typeof(IDomainEventHandler<>).MakeGenericType(domainEventType);
        var handlers = _serviceProvider.GetServices(handlerType);

        foreach (var handler in handlers)
        {
            cancellationToken.ThrowIfCancellationRequested();

            if (handler != null)
                await ExecuteHandler(handlerType, handler, domainEvent, cancellationToken);
        }
    }

    public async Task PublishEventsOfAsync(
        DomainEventQueue queue,
        CancellationToken cancellationToken = default
    )
    {
        while (queue.TryDequeueDomainEvent(out var domainEvent))
        {
            if (domainEvent != null)
                await PublishAsync(domainEvent, cancellationToken);
        }
    }

    private static Task ExecuteHandler(
        Type serviceType,
        object service,
        IDomainEvent domainEvent,
        CancellationToken cancellationToken
    )
    {
        var method = serviceType.GetMethod(nameof(IDomainEventHandler<IDomainEvent>.HandleAsync));

        if (method is null)
            throw new InvalidOperationException("method HandleAsync not found");

        if (!(method.Invoke(service, [domainEvent, cancellationToken]) is Task task))
            throw new InvalidOperationException("HandleAsync returned null");

        return task;
    }
}