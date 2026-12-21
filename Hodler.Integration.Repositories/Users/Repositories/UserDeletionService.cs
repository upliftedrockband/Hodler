using Hodler.Domain.Users.Ports;
using Hodler.Integration.Repositories.Outbox.Context;
using Hodler.Integration.Repositories.Portfolios.Context;
using Hodler.Integration.Repositories.Users.Context;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using User = Hodler.Integration.Repositories.Users.Entities.User;

namespace Hodler.Integration.Repositories.Users.Repositories;

/// <summary>
/// Deletes an account and everything derived from it: portfolios with their transactions,
/// wallets, chain history and exchange connections, pending outbox work for those portfolios,
/// settings, API keys and the Identity record. Runs inside the caller's transaction, so a
/// failure leaves the account untouched.
/// </summary>
internal sealed class UserDeletionService(
    UserDbContext userDbContext,
    PortfolioDbContext portfolioDbContext,
    OutboxDbContext outboxDbContext,
    UserManager<User> userManager
) : IUserDeletionService
{
    public async Task DeleteUserAsync(string userId, CancellationToken cancellationToken)
    {
        var portfolioIds = await portfolioDbContext.Portfolios
            .Where(portfolio => portfolio.UserId == userId)
            .Select(portfolio => portfolio.PortfolioId)
            .ToListAsync(cancellationToken);

        if (portfolioIds.Count > 0)
        {
            // Child rows cascade from the portfolio, but deleting them explicitly keeps this
            // independent of the database's foreign-key behaviour.
            await portfolioDbContext.Transactions.Where(row => portfolioIds.Contains(row.PortfolioId)).ExecuteDeleteAsync(cancellationToken);
            await portfolioDbContext.BlockchainTransactions.Where(row => portfolioIds.Contains(row.PortfolioId)).ExecuteDeleteAsync(cancellationToken);
            await portfolioDbContext.BitcoinWallets.Where(row => portfolioIds.Contains(row.PortfolioId)).ExecuteDeleteAsync(cancellationToken);
            await portfolioDbContext.ConnectedExchanges.Where(row => portfolioIds.Contains(row.PortfolioId)).ExecuteDeleteAsync(cancellationToken);
            await portfolioDbContext.Portfolios.Where(portfolio => portfolioIds.Contains(portfolio.PortfolioId)).ExecuteDeleteAsync(cancellationToken);

            // Queued events embed the portfolio id in their JSON payload; nothing left to do for them.
            foreach (var portfolioId in portfolioIds)
            {
                var marker = portfolioId.ToString();
                await outboxDbContext.OutboxMessages
                    .Where(message => message.Payload.Contains(marker))
                    .ExecuteDeleteAsync(cancellationToken);
            }
        }

        var user = await userManager.FindByIdAsync(userId)
            ?? throw new InvalidOperationException("Account not found.");
        var deleted = await userManager.DeleteAsync(user);

        if (!deleted.Succeeded)
            throw new InvalidOperationException("Could not delete the account: " + string.Join("; ", deleted.Errors.Select(error => error.Description)));
    }
}
