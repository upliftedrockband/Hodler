using Hodler.Domain.Shared.Events;
using Hodler.Integration.Repositories.Outbox;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace Hodler.Integration.Repositories;

internal sealed class HodlerTransactionService : ITransactionService
{
    private readonly NpgsqlConnection _connection;
    private readonly IEnumerable<DbContext> _dbContexts;
    private readonly OutboxCommitTracker _outboxCommitTracker;

    public HodlerTransactionService(
        NpgsqlConnection connection,
        IEnumerable<DbContext> dbContexts,
        OutboxCommitTracker outboxCommitTracker
    )
    {
        _connection = connection;
        _dbContexts = dbContexts;
        _outboxCommitTracker = outboxCommitTracker;
    }

    public async Task<ITransactionScope> BeginTransactionAsync(CancellationToken cancellationToken = default)
    {
        // Clear tracked changes so each retry attempt starts from a clean state
        foreach (var ctx in _dbContexts)
            ctx.ChangeTracker.Clear();

        var npgsqlTransaction = await _connection.BeginTransactionAsync(cancellationToken);

        // Enlist all contexts in the shared transaction
        foreach (var ctx in _dbContexts)
            await ctx.Database.UseTransactionAsync(npgsqlTransaction, cancellationToken);

        return new HodlerTransactionScope(npgsqlTransaction, _outboxCommitTracker);
    }
}

internal sealed class HodlerTransactionScope : ITransactionScope
{
    private readonly NpgsqlTransaction _transaction;
    private readonly OutboxCommitTracker _outboxCommitTracker;

    public HodlerTransactionScope(NpgsqlTransaction transaction, OutboxCommitTracker outboxCommitTracker)
    {
        _transaction = transaction;
        _outboxCommitTracker = outboxCommitTracker;
    }

    public async Task CommitAsync(CancellationToken cancellationToken)
    {
        await _transaction.CommitAsync(cancellationToken);

        // Queued events are visible to the processor only now; wake it instead of letting it poll.
        _outboxCommitTracker.Committed();
    }

    public async Task RollbackAsync(CancellationToken cancellationToken)
    {
        await _transaction.RollbackAsync(cancellationToken);
        _outboxCommitTracker.RolledBack();
    }

    public async ValueTask DisposeAsync() =>
        await _transaction.DisposeAsync();
}
