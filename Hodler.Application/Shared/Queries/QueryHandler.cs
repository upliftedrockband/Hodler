using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Users.Exceptions;
using MediatR;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Shared.Queries;

/// <summary>
/// Abstract base for query handlers that require retry logic on transient errors.
/// Retries the query on transient failures with linear back-off.
/// </summary>
public abstract class QueryHandler<TRequest, TResponse>(ILogger logger)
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
            catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
            {
                throw;
            }
            catch (AuthenticationException)
            {
                throw;
            }
            catch (Exception ex) when (ShouldRetry(ex))
            {
                lastException = ex;

                if (attempt < MaxRetries)
                {
                    await Task.Delay(TimeSpan.FromMilliseconds(RetryDelayBaseMs * attempt), cancellationToken);
                    continue;
                }

                logger.LogError(
                    message: "Attempt {Attempt} of {MaxRetries} failed while handling {RequestType} ({ExceptionType}).",
                    attempt,
                    MaxRetries,
                    typeof(TRequest).Name,
                    ex.GetType().Name
                );

                throw;
            }
        }

        var message = $"Handling of ({typeof(TRequest).Name}) failed after ({MaxRetries}) retries.";
        throw new InvalidOperationException(message, lastException);
    }

    /// <summary>The core query logic.</summary>
    protected abstract Task<TResponse> HandleQueryAsync(TRequest request, CancellationToken cancellationToken);

    /// <summary>
    /// Domain failures are deterministic and must never be retried. Caller cancellation and
    /// authentication failures are rejected before this filter is evaluated.
    /// Override to add retry logic for specific exception types.
    /// </summary>
    protected virtual bool ShouldRetry(Exception ex) =>
        ex is not DomainException and not AggregateDomainException;
}