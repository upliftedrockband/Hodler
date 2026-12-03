using Hodler.Application.Shared.Commands;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.SyncBitcoinWallet;

public class SyncBitcoinWalletCommandHandler(
    IPortfolioRepository portfolioRepository,
    IBitcoinBlockchainService blockchainService,
    IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
    ITransactionService transactionService,
    IPortfolioSummaryBroadcaster portfolioSummaryBroadcaster,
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

        var result = await portfolio.SyncBitcoinWalletAsync(
            command.WalletId,
            blockchainService,
            historicalBitcoinPriceProvider,
            cancellationToken
        );

        if (!result.IsSuccess)
            return new FailureResult(result.Failures);

        await portfolioRepository.StoreAsync(portfolio, cancellationToken);

        await portfolioSummaryBroadcaster.PushWalletsUpdatedAsync(
            portfolio.Id,
            cancellationToken
        );

        return new SuccessResult();
    }
}
