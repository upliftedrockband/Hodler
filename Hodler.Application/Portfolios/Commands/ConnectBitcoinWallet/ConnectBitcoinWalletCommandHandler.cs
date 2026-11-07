using Hodler.Application.Shared.Commands;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.ConnectBitcoinWallet;

public class ConnectBitcoinWalletCommandHandler(
    IPortfolioRepository portfolioRepository,
    IBitcoinBlockchainService blockchainService,
    IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
    ITransactionService transactionService,
    ILogger<ConnectBitcoinWalletCommandHandler> logger
) : CommandHandler<ConnectBitcoinWalletCommand, IResult>(transactionService, logger)
{
    protected override async Task<IResult> HandleCommandAsync(
        ConnectBitcoinWalletCommand command,
        CancellationToken cancellationToken
    )
    {
        var portfolio = await portfolioRepository.FindByAsync(command.UserId, cancellationToken);

        if (portfolio == null)
            return new FailureResult(new NoPortfolioFoundForUserFailure(command.UserId));

        var result = await portfolio.ConnectBitcoinWallet(
            command.Address,
            command.WalletName,
            blockchainService,
            historicalBitcoinPriceProvider,
            command.Avatar,
            command.TreatTransactionsAsInvestments,
            cancellationToken
        );

        if (result.IsSuccess)
            await portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return result;
    }
}