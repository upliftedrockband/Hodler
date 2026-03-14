using System.Data;
using Hodler.Domain.Shared.Events;
using Hodler.Integration.Repositories.Outbox.Context;
using Hodler.Integration.Repositories.Portfolios.Context;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace Hodler.Integration.Repositories;

internal sealed class HodlerTransactionService : ITransactionService
{
    private readonly NpgsqlConnection _connection;
    private readonly OutboxDbContext _outboxDbContext;
    private readonly PortfolioDbContext _portfolioDbContext;

    public HodlerTransactionService(
        NpgsqlConnection connection,
        PortfolioDbContext portfolioDbContext,
        OutboxDbContext outboxDbContext
    )
    {
        _connection = connection;
        _portfolioDbContext = portfolioDbContext;
        _outboxDbContext = outboxDbContext;
    }

    public async Task<ITransactionScope> BeginTransactionAsync(CancellationToken cancellationToken = default)
    {
        // Clear tracked changes so each retry attempt starts from a clean state
        _portfolioDbContext.ChangeTracker.Clear();
        _outboxDbContext.ChangeTracker.Clear();

        if (_connection.State != ConnectionState.Open)
            await _connection.OpenAsync(cancellationToken);

        var npgsqlTransaction = await _connection.BeginTransactionAsync(cancellationToken);

        // Enlist both contexts in the shared transaction — they use the same physical connection
        await _portfolioDbContext.Database.UseTransactionAsync(npgsqlTransaction, cancellationToken);
        await _outboxDbContext.Database.UseTransactionAsync(npgsqlTransaction, cancellationToken);

        return new HodlerTransactionScope(npgsqlTransaction, _connection);
    }
}

internal sealed class HodlerTransactionScope : ITransactionScope
{
    private readonly NpgsqlConnection _connection;
    private readonly NpgsqlTransaction _transaction;

    public HodlerTransactionScope(NpgsqlTransaction transaction, NpgsqlConnection connection)
    {
        _transaction = transaction;
        _connection = connection;
    }

    public Task CommitAsync(CancellationToken cancellationToken) =>
        _transaction.CommitAsync(cancellationToken);

    public Task RollbackAsync(CancellationToken cancellationToken) =>
        _transaction.RollbackAsync(cancellationToken);

    public async ValueTask DisposeAsync()
    {
        await _transaction.DisposeAsync();

        if (_connection.State == ConnectionState.Open)
            await _connection.CloseAsync();
    }
}
