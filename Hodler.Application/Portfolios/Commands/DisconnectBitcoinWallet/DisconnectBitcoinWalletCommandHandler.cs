using Hodler.Application.Shared.Commands;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.DisconnectBitcoinWallet;

public class DisconnectBitcoinWalletCommandHandler(
    IPortfolioRepository portfolioRepository,
    ITransactionService transactionService,
    ILogger<DisconnectBitcoinWalletCommandHandler> logger
) : CommandHandler<DisconnectBitcoinWalletCommand, IResult>(transactionService, logger)
{
    protected override async Task<IResult> HandleCommandAsync(
        DisconnectBitcoinWalletCommand command,
        CancellationToken cancellationToken
    )
    {
        var portfolio = await portfolioRepository.FindByAsync(command.WalletId, cancellationToken);

        if (portfolio == null)
            return new FailureResult(new BitcoinWalletIsNotConnectedFailure(command.WalletId));

        var result = portfolio.DisconnectBitcoinWallet(command.WalletId);

        if (result.IsSuccess)
            await portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return result;
    }
}