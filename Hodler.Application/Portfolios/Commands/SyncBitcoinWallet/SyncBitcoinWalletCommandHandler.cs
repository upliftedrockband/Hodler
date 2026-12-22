using Hodler.Application.Shared.Commands;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.SyncBitcoinWallet;

/// <summary>
/// Queues a retry of the wallet's on-chain import. The actual fetch runs asynchronously through
/// the outbox processor so the HTTP request stays short and never holds a transaction open.
/// </summary>
public class SyncBitcoinWalletCommandHandler(
    IPortfolioRepository portfolioRepository,
    ITransactionService transactionService,
    ILogger<SyncBitcoinWalletCommandHandler> logger
) : CommandHandler<SyncBitcoinWalletCommand, IResult>(transactionService, logger)
{
    protected override async Task<IResult> HandleCommandAsync(
        SyncBitcoinWalletCommand command,
        CancellationToken cancellationToken
    )
    {
        var portfolio = await portfolioRepository.FindByAsync(command.UserId, cancellationToken);

        if (portfolio == null)
            return new FailureResult(new NoPortfolioFoundForUserFailure(command.UserId));

        var result = portfolio.RequestBitcoinWalletSync(command.WalletId);

        if (!result.IsSuccess)
            return result;

        await portfolioRepository.StoreAsync(portfolio, cancellationToken);
        return new SuccessResult();
    }
}
