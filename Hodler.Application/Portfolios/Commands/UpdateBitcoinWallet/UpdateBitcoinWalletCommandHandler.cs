using Hodler.Application.Shared.Commands;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.UpdateBitcoinWallet;

public class UpdateBitcoinWalletCommandHandler(
    IPortfolioRepository portfolioRepository,
    ITransactionService transactionService,
    ILogger<UpdateBitcoinWalletCommandHandler> logger
) : CommandHandler<UpdateBitcoinWalletCommand, IResult>(transactionService, logger)
{
    protected override async Task<IResult> HandleCommandAsync(
        UpdateBitcoinWalletCommand command,
        CancellationToken cancellationToken
    )
    {
        var portfolio = await portfolioRepository.FindByAsync(command.UserId, cancellationToken);

        if (portfolio == null)
            return new FailureResult(new BitcoinWalletIsNotConnectedFailure(command.WalletId));

        var result = portfolio.UpdateBitcoinWallet(
            command.WalletId,
            command.WalletName,
            command.Avatar
        );

        if (result.IsSuccess)
            await portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return result;
    }
}
