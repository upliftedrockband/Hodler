using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.ConnectedExchanges;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Integration.Repositories.Portfolios.Context;
using Hodler.Integration.Repositories.Portfolios.Entities;
using Mapster;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Npgsql;
using BitcoinWallet = Hodler.Integration.Repositories.Portfolios.Entities.BitcoinWallet;
using BlockchainTransaction = Hodler.Integration.Repositories.Portfolios.Entities.BlockchainTransaction;
using Portfolio = Hodler.Integration.Repositories.Portfolios.Entities.Portfolio;
using ConnectedExchange = Hodler.Integration.Repositories.Portfolios.Entities.ConnectedExchange;

namespace Hodler.Integration.Repositories.Portfolios.Repositories;

internal class PortfolioRepository : AggregateRootRepository<IPortfolio>, IPortfolioRepository
{
    private readonly PortfolioDbContext _context;
    private readonly ILogger<PortfolioRepository> _logger;

    public PortfolioRepository(
        PortfolioDbContext context,
        IDomainEventDispatcher domainEventDispatcher,
        IQueuedDomainEventStore queuedDomainEventStore,
        ILogger<PortfolioRepository> logger
    ) : base(domainEventDispatcher, queuedDomainEventStore)
    {
        _context = context;
        _logger = logger;
    }


    public async Task<IPortfolio?> FindByAsync(
        UserId userId,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        var rawUserId = userId.Value.ToString();
        var entity = await IncludeAggregate()
            .Where(x => x.UserId == rawUserId)
            .FirstOrDefaultAsync(cancellationToken);

        return entity?.Adapt<IPortfolio>();
    }

    public async Task<IPortfolio?> FindByAsync(
        PortfolioId portfolioId,
        CancellationToken cancellationToken = default
    )
    {
        var portfolio = await IncludeAggregate()
            .FirstOrDefaultAsync(x => x.PortfolioId == portfolioId.Value, cancellationToken);

        return portfolio?.Adapt<IPortfolio>();
    }


    protected override async Task SaveChangesAsync(IPortfolio aggregateRoot, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(aggregateRoot);

        cancellationToken.ThrowIfCancellationRequested();

        if (_context.Database.CurrentTransaction is null)
            _logger.LogWarning(
                "Storing portfolio {PortfolioId} without an active database transaction.",
                aggregateRoot.Id
            );

        // Always persist from a clean change tracker so a retry after a concurrency
        // conflict reads the fresh row (including its xmin) instead of reusing stale state.
        _context.ChangeTracker.Clear();

        try
        {
            var existingDbEntity = await _context.Portfolios
                .Include(x => x.ManualTransactions)
                .Include(x => x.BitcoinWallets)
                .Include(x => x.ConnectedExchanges)
                .FirstOrDefaultAsync(t => t.PortfolioId == aggregateRoot.Id.Value, cancellationToken);

            var entity = aggregateRoot.Adapt<IPortfolio, Portfolio>();
            var entityChanger = Guid.Parse(entity.UserId);
            var changeTimeStamp = DateTimeOffset.UtcNow;
            if (existingDbEntity is null)
            {
                entity.CreatedAt = changeTimeStamp;
                entity.CreatedBy = entityChanger;
                await _context.AddAsync(entity, cancellationToken);
            }
            else
            {
                // Update only mutable fields; copying the whole adapted entity could
                // try to change the primary key or audit metadata.
                existingDbEntity.DisplayCurrency = entity.DisplayCurrency;
                existingDbEntity.TaxExemptionMinimumHoldingPeriod = entity.TaxExemptionMinimumHoldingPeriod;
                existingDbEntity.UpdatedAt = changeTimeStamp;
                existingDbEntity.UpdatedBy = entityChanger;
                _context.Entry(existingDbEntity).State = EntityState.Modified;
            }

            await ChangeTransactions(aggregateRoot, entity, cancellationToken);
            await ChangeBitcoinWallets(aggregateRoot, entity, cancellationToken);
            await ChangeConnectedExchanges(aggregateRoot, entity, cancellationToken);

            await _context.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateConcurrencyException exception)
        {
            _logger.LogWarning(
                "Concurrent update detected while storing portfolio {PortfolioId}; the caller will reload and retry.",
                aggregateRoot.Id
            );
            throw new ConcurrencyConflictException(exception);
        }
        catch (DbUpdateException exception) when (IsDuplicatePortfolioViolation(exception))
        {
            _context.ChangeTracker.Clear();
            _logger.LogWarning(
                "Portfolio insert conflicted with an existing portfolio for the same user; reloading."
            );

            // A failed statement aborts an outer PostgreSQL transaction, so a
            // command handler must roll back and retry instead of reloading here.
            if (_context.Database.CurrentTransaction is not null)
                throw new ConcurrencyConflictException(exception);

            throw new DuplicatePortfolioException(exception);
        }
        catch (Exception exception)
        {
            _logger.LogError(
                "Error while storing portfolio {PortfolioId}: {ExceptionType}",
                aggregateRoot.Id,
                exception.GetType().Name
            );
            throw;
        }
    }

    private static bool IsDuplicatePortfolioViolation(DbUpdateException exception) =>
        exception.InnerException is PostgresException
        {
            SqlState: PostgresErrorCodes.UniqueViolation,
            ConstraintName: PortfolioConfiguration.UserIdIndexName
        };

    private async Task ChangeBitcoinWallets(IPortfolio aggregateRoot, Portfolio entity, CancellationToken cancellationToken)
    {
        var entityChanger = Guid.Parse(entity.UserId);
        var changeTimeStamp = DateTimeOffset.UtcNow;
        var existingEntities = await _context.BitcoinWallets
            .Where(x => x.PortfolioId == entity.PortfolioId)
            .ToListAsync(cancellationToken);

        var newEntities = aggregateRoot.BitcoinWallets
            .Select(x => x.Adapt<IBitcoinWallet, BitcoinWallet>())
            .ToList();

        var toRemove = existingEntities.Except(newEntities).ToList();
        _context.RemoveRange(toRemove);

        foreach (var newEntity in newEntities)
        {
            var existingEntity = existingEntities
                .FirstOrDefault(x => x.BitcoinWalletId == newEntity.BitcoinWalletId);

            if (existingEntity is not null && existingEntity != newEntity)
            {
                newEntity.UpdatedAt = changeTimeStamp;
                newEntity.UpdatedBy = entityChanger;
                _context.Entry(existingEntity).CurrentValues.SetValues(newEntity);
                _context.Entry(existingEntity).State = EntityState.Modified;
                await ChangeBlockchainTransactions(newEntity, existingEntity, cancellationToken);
                continue;
            }

            newEntity.CreatedAt = changeTimeStamp;
            newEntity.CreatedBy = entityChanger;
            await _context.AddAsync(newEntity, cancellationToken);
            await _context.AddRangeAsync(newEntity.BlockchainTransactions, cancellationToken);
        }
    }

    private async Task ChangeTransactions(
        IPortfolio aggregateRoot,
        Portfolio entity,
        CancellationToken cancellationToken
    )
    {
        var entityChanger = Guid.Parse(entity.UserId);
        var changeTimeStamp = DateTimeOffset.UtcNow;
        var existingEntities = await _context.Transactions
            .Where(x => x.PortfolioId == entity.PortfolioId)
            .ToListAsync(cancellationToken);

        var newEntities = aggregateRoot.ManualTransactions
            .Select(x => x.Adapt<Transaction, ManualTransaction>())
            .ToList();

        var toRemove = existingEntities.Except(newEntities).ToList();

        if (toRemove.Count > 0)
            _context.RemoveRange(toRemove);

        var toAdd = new List<ManualTransaction>();
        foreach (var newEntity in newEntities)
        {
            var existingEntity = existingEntities
                .FirstOrDefault(x => x.TransactionId == newEntity.TransactionId);

            if (existingEntity is not null && existingEntity != newEntity)
            {
                newEntity.TransactionId = existingEntity.TransactionId;
                newEntity.CreatedAt = existingEntity.CreatedAt;
                newEntity.CreatedBy = existingEntity.CreatedBy;
                newEntity.UpdatedAt = changeTimeStamp;
                newEntity.UpdatedBy = entityChanger;
                _context.Entry(existingEntity).CurrentValues.SetValues(newEntity);
                _context.Entry(existingEntity).State = EntityState.Modified;
                continue;
            }

            newEntity.CreatedAt = changeTimeStamp;
            newEntity.CreatedBy = entityChanger;
            toAdd.Add(newEntity);
        }

        if (toAdd.Count > 0)
            await _context.AddRangeAsync(toAdd, cancellationToken);
    }

    private async Task ChangeBlockchainTransactions(
        BitcoinWallet currentWallet,
        BitcoinWallet existingWallet,
        CancellationToken cancellationToken
    )
    {
        var existingEntities = await _context.BlockchainTransactions
            .Where(x => x.BitcoinWalletId == existingWallet.BitcoinWalletId)
            .ToListAsync(cancellationToken);

        var newEntities = currentWallet.BlockchainTransactions;

        var toRemove = existingEntities.Except(newEntities).ToList();
        _context.RemoveRange(toRemove);

        var toAdd = new List<BlockchainTransaction>();

        foreach (var newEntity in newEntities)
        {
            var existingEntity = existingEntities
                .FirstOrDefault(x => x.TransactionHash == newEntity.TransactionHash);

            if (existingEntity is not null && existingEntity != newEntity)
            {
                newEntity.UpdatedAt = DateTimeOffset.UtcNow;
                _context.Entry(existingEntity).CurrentValues.SetValues(newEntity);
                _context.Entry(existingEntity).State = EntityState.Modified;
                continue;
            }

            newEntity.CreatedAt = DateTimeOffset.UtcNow;
            toAdd.Add(newEntity);
        }

        if (toAdd.Count > 0)
            await _context.AddRangeAsync(toAdd, cancellationToken);
    }

    private async Task ChangeConnectedExchanges(IPortfolio aggregateRoot, Portfolio entity, CancellationToken cancellationToken)
    {
        var entityChanger = Guid.Parse(entity.UserId);
        var changeTimeStamp = DateTimeOffset.UtcNow;

        var existingEntities = await _context.ConnectedExchanges
            .Where(x => x.PortfolioId == entity.PortfolioId)
            .ToListAsync(cancellationToken);

        var newEntities = aggregateRoot.ConnectedExchanges
            .Select(x => x.Adapt<IConnectedExchange, ConnectedExchange>())
            .ToList();

        var toRemove = existingEntities.Except(newEntities).ToList();
        _context.RemoveRange(toRemove);

        var toAdd = new List<ConnectedExchange>();
        foreach (var newEntity in newEntities)
        {
            var existingEntity = existingEntities
                .FirstOrDefault(x => x.ConnectedExchangeId == newEntity.ConnectedExchangeId);

            if (existingEntity is not null && existingEntity != newEntity)
            {
                newEntity.UpdatedAt = changeTimeStamp;
                newEntity.UpdatedBy = entityChanger;
                _context.Entry(existingEntity).CurrentValues.SetValues(newEntity);
                _context.Entry(existingEntity).State = EntityState.Modified;
                continue;
            }

            newEntity.CreatedAt = changeTimeStamp;
            newEntity.CreatedBy = entityChanger;
            toAdd.Add(newEntity);
        }

        if (toAdd.Count > 0)
            await _context.AddRangeAsync(toAdd, cancellationToken);
    }

    private IQueryable<Portfolio> IncludeAggregate() =>
        _context.Portfolios
            .AsNoTracking()
            .AsSplitQuery()
            .Include(x => x.ManualTransactions)
            .Include(x => x.BitcoinWallets)
            .ThenInclude(x => x.BlockchainTransactions)
            .Include(x => x.ConnectedExchanges);
}