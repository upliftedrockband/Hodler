using System.Text.Json;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Integration.Repositories.Outbox.Context;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.Repositories.Outbox;

/// <summary>
/// Processes queued domain events from the transactional outbox.
/// </summary>
/// <remarks>
/// A message is claimed in a short transaction (incrementing its retry counter inside
/// <c>FOR UPDATE SKIP LOCKED</c>), then handled in a separate scope. Nothing holds a database
/// transaction open while a handler talks to external services, which matters for imports that can
/// take minutes for addresses with tens of thousands of transactions.
/// </remarks>
public class OutboxMessageProcessor : BackgroundService
{
    private const int MaxRetryCount = 3;
    // Commits that queue events wake the processor through OutboxSignal; the idle poll only
    // picks up retries of failed messages and rows written by another process.
    internal static readonly TimeSpan IdlePollingInterval = TimeSpan.FromSeconds(30);

    private readonly ILogger<OutboxMessageProcessor> _logger;
    private readonly IServiceProvider _serviceProvider;
    private readonly OutboxSignal _signal;

    public OutboxMessageProcessor(
        IServiceProvider serviceProvider,
        OutboxSignal signal,
        ILogger<OutboxMessageProcessor> logger
    )
    {
        _serviceProvider = serviceProvider;
        _signal = signal;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _logger.LogInformation("Outbox message processor started");

        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                // Drain everything that is ready before sleeping again.
                while (await ProcessNextMessageAsync(stoppingToken))
                {
                }
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
            catch (Exception ex)
            {
                _logger.LogError(
                    "Error processing outbox messages ({ExceptionType})",
                    ex.GetType().Name
                );
            }

            try
            {
                await _signal.WaitAsync(IdlePollingInterval, stoppingToken);
            }
            catch (OperationCanceledException)
            {
                break;
            }
        }
    }

    private async Task<bool> ProcessNextMessageAsync(CancellationToken cancellationToken)
    {
        var claim = await ClaimNextMessageAsync(cancellationToken);

        if (claim is null)
            return false;

        await ProcessMessageAsync(claim, cancellationToken);

        return true;
    }

    private async Task<ClaimedOutboxMessage?> ClaimNextMessageAsync(CancellationToken cancellationToken)
    {
        await using var scope = _serviceProvider.CreateAsyncScope();
        var dbContext = scope.ServiceProvider.GetRequiredService<OutboxDbContext>();

        await using var transaction = await dbContext.Database.BeginTransactionAsync(cancellationToken);

        // A crash between claim and completion consumes an attempt. Retire rows that have no
        // attempts left so they stop being selected without ever being resolved.
        await dbContext.Database.ExecuteSqlRawAsync(
            """
            UPDATE "OutboxMessages"
            SET "ProcessedOn" = now(), "Error" = COALESCE("Error", 'Retry limit reached')
            WHERE "ProcessedOn" IS NULL AND "RetryCount" >= {0}
            """,
            [MaxRetryCount],
            cancellationToken
        );

        // SELECT ... FOR UPDATE SKIP LOCKED locks the row so other instances skip it, while the
        // retry counter increment makes the claim durable once this short transaction commits.
        var message = await dbContext
            .OutboxMessages.FromSqlRaw(
                """
                SELECT * FROM "OutboxMessages"
                WHERE "ProcessedOn" IS NULL AND "RetryCount" < {0}
                ORDER BY "OccurredOn"
                LIMIT {1}
                FOR UPDATE SKIP LOCKED
                """,
                MaxRetryCount,
                1
            )
            .FirstOrDefaultAsync(cancellationToken);

        if (message is null)
        {
            await transaction.RollbackAsync(cancellationToken);
            return null;
        }

        if (string.IsNullOrWhiteSpace(message.Payload))
        {
            await transaction.RollbackAsync(cancellationToken);
            return null;
        }

        message.RetryCount++;

        await dbContext.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return new ClaimedOutboxMessage(
            message.Id,
            message.EventType,
            message.Payload,
            message.RetryCount
        );
    }

    private async Task ProcessMessageAsync(
        ClaimedOutboxMessage claim,
        CancellationToken cancellationToken
    )
    {
        _logger.LogInformation(
            "Processing outbox message {Id} of type {Type} (attempt {Attempt}/{MaxAttempt})",
            claim.Id,
            claim.EventType,
            claim.RetryCount,
            MaxRetryCount
        );

        await using var scope = _serviceProvider.CreateAsyncScope();

        try
        {
            var domainEvent = Deserialize(claim, out var deserializationError);

            if (domainEvent is null)
            {
                await MarkFailedAsync(claim.Id, deserializationError!, canRetry: false, cancellationToken);
                return;
            }

            var dispatcher = scope.ServiceProvider.GetRequiredService<IDomainEventDispatcher>();
            await dispatcher.PublishAsync(domainEvent, cancellationToken);

            await DeleteAsync(claim.Id, cancellationToken);

            _logger.LogInformation(
                "Successfully processed outbox message {Id} of type {Type}",
                claim.Id,
                claim.EventType
            );
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (AggregateDomainException exception)
        {
            // Deterministic failures never change on retry.
            _logger.LogError(
                "Outbox message {Id} failed with a domain error ({ExceptionType})",
                claim.Id,
                exception.GetType().Name
            );
            await MarkFailedAsync(claim.Id, exception.Message, canRetry: false, cancellationToken);
        }
        catch (DomainException exception)
        {
            _logger.LogError(
                "Outbox message {Id} failed with a domain error ({ExceptionType})",
                claim.Id,
                exception.GetType().Name
            );
            await MarkFailedAsync(claim.Id, exception.Message, canRetry: false, cancellationToken);
        }
        catch (Exception exception)
        {
            var canRetry = claim.RetryCount < MaxRetryCount;

            _logger.LogError(
                "Failed to process outbox message {Id} (retry {RetryCount}/{MaxRetry}, {ExceptionType})",
                claim.Id,
                claim.RetryCount,
                MaxRetryCount,
                exception.GetType().Name
            );

            await MarkFailedAsync(claim.Id, exception.GetType().Name, canRetry, cancellationToken);
        }
    }

    private static IDomainEvent? Deserialize(
        ClaimedOutboxMessage claim,
        out string? error
    )
    {
        var eventType = Type.GetType(claim.EventType);

        if (eventType is null)
        {
            error = $"Cannot resolve type: {claim.EventType}";
            return null;
        }

        try
        {
            error = null;

            if (JsonSerializer.Deserialize(claim.Payload, eventType) is IDomainEvent domainEvent)
                return domainEvent;

            error = "Deserialization returned null";
            return null;
        }
        catch (JsonException exception)
        {
            error = $"Cannot deserialize payload: {exception.Message}";
            return null;
        }
    }

    private async Task DeleteAsync(Guid messageId, CancellationToken cancellationToken)
    {
        await using var scope = _serviceProvider.CreateAsyncScope();
        var dbContext = scope.ServiceProvider.GetRequiredService<OutboxDbContext>();

        var message = await dbContext.OutboxMessages.FindAsync([messageId], cancellationToken);

        if (message is null)
            return;

        dbContext.OutboxMessages.Remove(message);
        await dbContext.SaveChangesAsync(cancellationToken);
    }

    private async Task MarkFailedAsync(
        Guid messageId,
        string error,
        bool canRetry,
        CancellationToken cancellationToken
    )
    {
        await using var scope = _serviceProvider.CreateAsyncScope();
        var dbContext = scope.ServiceProvider.GetRequiredService<OutboxDbContext>();

        var message = await dbContext.OutboxMessages.FindAsync([messageId], cancellationToken);

        if (message is null)
            return;

        message.Error = error;

        if (!canRetry)
            message.ProcessedOn = DateTimeOffset.UtcNow;

        await dbContext.SaveChangesAsync(cancellationToken);
    }

    private sealed record ClaimedOutboxMessage(
        Guid Id,
        string EventType,
        string Payload,
        int RetryCount
    );
}
