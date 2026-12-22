using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Users.Exceptions;
using MediatR;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Shared.Commands;

/// <summary>
/// Abstract base for command handlers that require a database transaction.
/// Begins a transaction before executing the command, commits on success,
/// rolls back on failure, and retries on transient errors.
/// </summary>
public abstract class CommandHandler<TRequest, TResponse>(ITransactionService transactionService, ILogger logger)
    : IRequestHandler<TRequest, TResponse>
    where TRequest : IRequest<TResponse>
{
    private const int MaxRetries = 10;
    private const int RetryDelayBaseMs = 100;

    public async Task<TResponse> Handle(TRequest request, CancellationToken cancellationToken)
    {
        Exception? lastException = null;

        for (var attempt = 1; attempt <= MaxRetries; attempt++)
        {
            await using var transaction = await transactionService.BeginTransactionAsync(cancellationToken);

            try
            {
                var result = await HandleCommandAsync(request, cancellationToken);
                await transaction.CommitAsync(cancellationToken);
                return result;
            }
            catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
            {
                throw;
            }
            catch (AuthenticationException)
            {
                throw;
            }
            catch (Exception exception) when (ShouldRetry(exception))
            {
                lastException = exception;

                if (attempt < MaxRetries)
                {
                    await transaction.RollbackAsync(cancellationToken);
                    await Task.Delay(TimeSpan.FromMilliseconds(RetryDelayBaseMs * attempt), cancellationToken);
                    continue;
                }

                logger.LogError(
                    message: "Attempt {Attempt} of {MaxRetries} failed while handling {RequestType} ({ExceptionType}).",
                    attempt,
                    MaxRetries,
                    typeof(TRequest).Name,
                    exception.GetType().Name
                );

                throw;
            }
        }

        var message = $"Handling of ({typeof(TRequest).Name}) failed after ({MaxRetries}) retries.";
        throw new InvalidOperationException(message, lastException);
    }

    /// <summary>The core command logic, executed within an active database transaction.</summary>
    protected abstract Task<TResponse> HandleCommandAsync(TRequest request, CancellationToken cancellationToken);

    /// <summary>
    /// Domain failures are deterministic and must never be retried. Caller cancellation and
    /// authentication failures are rejected before this filter is evaluated.
    /// Override to add retry logic for specific exception types (e.g. serialization failures).
    /// </summary>
    protected virtual bool ShouldRetry(Exception ex) =>
        ex is not DomainException and not AggregateDomainException;
}