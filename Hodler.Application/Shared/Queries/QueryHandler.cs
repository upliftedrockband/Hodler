using Hodler.Domain.Shared.Exceptions;
using MediatR;

namespace Hodler.Application.Shared.Queries;

/// <summary>
/// Abstract base for query handlers that require retry logic on transient errors.
/// Retries the query on transient failures with linear back-off.
/// </summary>
public abstract class QueryHandler<TRequest, TResponse>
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
            try
            {
                return await HandleQueryAsync(request, cancellationToken);
            }
            catch (Exception ex) when (ShouldRetry(ex))
            {
                lastException = ex;

                if (attempt < MaxRetries)
                {
                    await Task.Delay(TimeSpan.FromMilliseconds(RetryDelayBaseMs * attempt), cancellationToken);
                    continue;
                }

                break;
            }
        }

        var message = $"Handling of ({typeof(TRequest).Name}) failed after ({MaxRetries}) retries.";
        throw new InvalidOperationException(message, lastException);
    }

    /// <summary>The core query logic.</summary>
    protected abstract Task<TResponse> HandleQueryAsync(TRequest request, CancellationToken cancellationToken);

    /// <summary>
    /// Returns true when the exception is considered transient and the query should be retried.
    /// Override to add retry logic for specific exception types.
    /// </summary>
    protected virtual bool ShouldRetry(Exception ex) => ex is not DomainException && ex is not OperationCanceledException;
}