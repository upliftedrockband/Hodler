using Hodler.Application.Shared.Commands;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.DisconnectExchange;

public class DisconnectExchangeCommandHandler(
    IPortfolioRepository portfolioRepository,
    ITransactionService transactionService,
    ILogger<DisconnectExchangeCommandHandler> logger
) : CommandHandler<DisconnectExchangeCommand, IResult>(transactionService, logger)
{
    protected override async Task<IResult> HandleCommandAsync(
        DisconnectExchangeCommand command,
        CancellationToken cancellationToken
    )
    {
        var portfolio = await portfolioRepository.FindByAsync(command.UserId, cancellationToken);

        if (portfolio == null)
            return new FailureResult(new NoPortfolioFoundForUserFailure(command.UserId));

        var result = portfolio.DisconnectExchange(command.ExchangeName, command.RemoveTransactions);

        if (result.IsSuccess)
            await portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return result;
    }
}