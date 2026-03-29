using Hodler.Domain.Shared.Events;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace Hodler.Integration.Repositories;

internal sealed class HodlerTransactionService : ITransactionService
{
    private readonly NpgsqlConnection _connection;
    private readonly IEnumerable<DbContext> _dbContexts;

    public HodlerTransactionService(
        NpgsqlConnection connection,
        IEnumerable<DbContext> dbContexts
    )
    {
        _connection = connection;
        _dbContexts = dbContexts;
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

        return new HodlerTransactionScope(npgsqlTransaction);
    }
}

internal sealed class HodlerTransactionScope : ITransactionScope
{
    private readonly NpgsqlTransaction _transaction;

    public HodlerTransactionScope(NpgsqlTransaction transaction)
    {
        _transaction = transaction;
    }

    public Task CommitAsync(CancellationToken cancellationToken) =>
        _transaction.CommitAsync(cancellationToken);

    public Task RollbackAsync(CancellationToken cancellationToken) =>
        _transaction.RollbackAsync(cancellationToken);

    public async ValueTask DisposeAsync() =>
        await _transaction.DisposeAsync();
}
