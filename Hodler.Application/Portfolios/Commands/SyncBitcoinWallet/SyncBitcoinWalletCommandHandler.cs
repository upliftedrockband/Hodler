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
    ILogger<SyncBitcoinWalletCommandHandler> logger
) : CommandHandler<SyncBitcoinWalletCommand, IResult>(transactionService, logger)
{
    protected override async Task<IResult> HandleCommandAsync(
        SyncBitcoinWalletCommand command,
        CancellationToken cancellationToken
    )
    {
        var portfolio = await portfolioRepository.FindByAsync(command.WalletId, cancellationToken);

        if (portfolio == null)
            return new FailureResult(new BitcoinWalletIsNotConnectedFailure(command.WalletId));

        var result = await portfolio.SyncBitcoinWalletAsync(
            command.WalletId,
            blockchainService,
            historicalBitcoinPriceProvider,
            cancellationToken
        );

        if (result.Changed)
            await portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return new SuccessResult();
    }
}