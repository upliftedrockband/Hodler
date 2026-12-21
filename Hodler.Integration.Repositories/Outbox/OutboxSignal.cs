namespace Hodler.Integration.Repositories.Outbox;

/// <summary>
/// Wakes the <see cref="OutboxMessageProcessor"/> as soon as a transaction that wrote outbox rows
/// commits, so an idle instance does not have to poll the database every few seconds.
/// </summary>
public sealed class OutboxSignal
{
    private readonly SemaphoreSlim _semaphore = new(0, 1);

    /// <summary>Requests a processing pass. Several notifications before the next pass collapse into one.</summary>
    public void Notify()
    {
        try
        {
            _semaphore.Release();
        }
        catch (SemaphoreFullException)
        {
            // A pass is already pending.
        }
    }

    /// <summary>Waits for a notification or until <paramref name="timeout"/> elapses.</summary>
    public Task<bool> WaitAsync(TimeSpan timeout, CancellationToken cancellationToken) =>
        _semaphore.WaitAsync(timeout, cancellationToken);
}

/// <summary>
/// Remembers, per scope, whether the current transaction wrote outbox rows, so the commit can
/// notify the processor only when there is something to process.
/// </summary>
internal sealed class OutboxCommitTracker(OutboxSignal signal)
{
    private bool _pending;

    public void MarkPending() => _pending = true;

    public void Committed()
    {
        if (!_pending)
            return;

        _pending = false;
        signal.Notify();
    }

    public void RolledBack() => _pending = false;
}
