using System.Text.Json;
using Hodler.Domain.Shared.Events;
using Hodler.Integration.Repositories.Outbox.Context;
using Hodler.Integration.Repositories.Outbox.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.Repositories.Outbox;

public class OutboxMessageProcessor : BackgroundService
{
    private const int MaxRetryCount = 3;
    private const int BatchSize = 1;
    private static readonly TimeSpan PollingInterval = TimeSpan.FromSeconds(10);
    private readonly ILogger<OutboxMessageProcessor> _logger;
    private readonly IServiceProvider _serviceProvider;

    public OutboxMessageProcessor(
        IServiceProvider serviceProvider,
        ILogger<OutboxMessageProcessor> logger
    )
    {
        _serviceProvider = serviceProvider;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _logger.LogInformation("Outbox message processor started");

        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                await ProcessPendingMessagesAsync(stoppingToken);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error processing outbox messages");
            }

            await Task.Delay(PollingInterval, stoppingToken);
        }
    }

    private async Task ProcessPendingMessagesAsync(CancellationToken cancellationToken)
    {
        await using var scope = _serviceProvider.CreateAsyncScope();
        var dbContext = scope.ServiceProvider.GetRequiredService<OutboxDbContext>();

        // Use a transaction with row-level locking to prevent double-processing across instances
        await using var transaction = await dbContext.Database.BeginTransactionAsync(cancellationToken);

        // Enlist all other DbContexts (Portfolio, BitcoinPrice, User, etc.) in the same
        // transaction. All contexts share the same NpgsqlConnection, and event handlers
        // resolved from this scope may use any of them. Without enlisting, SaveChangesAsync
        // on an un-enlisted context would try to begin a nested transaction and fail.
        var dbTransaction = transaction.GetDbTransaction();
        foreach (var ctx in scope.ServiceProvider.GetServices<DbContext>())
        {
            if (!ReferenceEquals(ctx, dbContext))
                await ctx.Database.UseTransactionAsync(dbTransaction, cancellationToken);
        }

        try
        {
            // SELECT ... FOR UPDATE SKIP LOCKED: locks the rows so other instances skip them
            var messages = await dbContext.OutboxMessages
                .FromSqlRaw(
                    """
                    SELECT * FROM "OutboxMessages"
                    WHERE "ProcessedOn" IS NULL AND "RetryCount" < {0}
                    ORDER BY "OccurredOn"
                    LIMIT {1}
                    FOR UPDATE SKIP LOCKED
                    """,
                    MaxRetryCount,
                    BatchSize
                )
                .ToListAsync(cancellationToken);

            if (messages.Count == 0)
            {
                await transaction.CommitAsync(cancellationToken);
                return;
            }

            _logger.LogInformation("Processing {Count} outbox messages", messages.Count);

            foreach (var message in messages)
            {
                await ProcessMessageAsync(message, scope.ServiceProvider, cancellationToken);
            }

            // Delete successfully processed messages instead of leaving them in the table
            var successfulMessages = messages.Where(m => m.ProcessedOn != null && m.Error == null).ToList();
            if (successfulMessages.Count > 0)
                dbContext.OutboxMessages.RemoveRange(successfulMessages);

            await dbContext.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error during outbox batch processing, rolling back");
            await transaction.RollbackAsync(cancellationToken);
        }
    }

    private async Task ProcessMessageAsync(
        OutboxMessage message,
        IServiceProvider scopedServiceProvider,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var eventType = Type.GetType(message.EventType);

            if (eventType is null)
            {
                _logger.LogWarning("Cannot resolve event type {EventType} for outbox message {Id}",
                    message.EventType, message.Id);
                message.Error = $"Cannot resolve type: {message.EventType}";
                message.RetryCount = MaxRetryCount;
                message.ProcessedOn = DateTimeOffset.UtcNow;
                return;
            }

            var domainEvent = JsonSerializer.Deserialize(message.Payload, eventType) as IDomainEvent;

            if (domainEvent is null)
            {
                _logger.LogWarning("Cannot deserialize outbox message {Id}", message.Id);
                message.Error = "Deserialization returned null";
                message.RetryCount = MaxRetryCount;
                message.ProcessedOn = DateTimeOffset.UtcNow;
                return;
            }

            // Resolve handlers directly — don't go through the dispatcher to avoid re-persisting to outbox
            var domainEventType = domainEvent.GetType();
            var handlerType = typeof(IDomainEventHandler<>).MakeGenericType(domainEventType);
            var handlers = scopedServiceProvider.GetServices(handlerType);

            foreach (var handler in handlers)
            {
                cancellationToken.ThrowIfCancellationRequested();

                if (handler is null) continue;

                var method = handlerType.GetMethod("HandleAsync");
                if (method?.Invoke(handler, [domainEvent, cancellationToken]) is Task task)
                    await task;
            }

            message.ProcessedOn = DateTimeOffset.UtcNow;
            message.Error = null;

            _logger.LogInformation("Successfully processed outbox message {Id} of type {Type}",
                message.Id, message.EventType);
        }
        catch (Exception ex)
        {
            message.RetryCount++;
            message.Error = ex.Message;

            if (message.RetryCount >= MaxRetryCount)
                message.ProcessedOn = DateTimeOffset.UtcNow;

            _logger.LogError(ex,
                "Failed to process outbox message {Id} (retry {RetryCount}/{MaxRetry})",
                message.Id, message.RetryCount, MaxRetryCount);
        }
    }
}