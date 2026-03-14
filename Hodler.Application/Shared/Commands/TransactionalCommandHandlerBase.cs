using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Exceptions;
using MediatR;

namespace Hodler.Application.Shared.Commands;

/// <summary>
/// Abstract base for command handlers that require a database transaction.
/// Begins a transaction before executing the command, commits on success,
/// rolls back on failure, and retries on transient errors.
/// </summary>
public abstract class TransactionalCommandHandlerBase<TRequest, TResponse>(ITransactionService transactionService)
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
            catch (Exception ex) when (ShouldRetry(ex) && attempt < MaxRetries)
            {
                lastException = ex;
                await transaction.RollbackAsync(cancellationToken);
                await Task.Delay(TimeSpan.FromMilliseconds(RetryDelayBaseMs * attempt), cancellationToken);
            }
            catch
            {
                await transaction.RollbackAsync(cancellationToken);
                throw;
            }
        }

        throw lastException ?? new InvalidOperationException("All transaction retries exhausted.");
    }

    /// <summary>The core command logic, executed within an active database transaction.</summary>
    protected abstract Task<TResponse> HandleCommandAsync(TRequest request, CancellationToken cancellationToken);

    /// <summary>
    /// Returns true when the exception is considered transient and the command should be retried.
    /// Override to add retry logic for specific exception types (e.g. serialization failures).
    /// </summary>
    protected virtual bool ShouldRetry(Exception ex)
    {
        return ex is not DomainException;
    }
}