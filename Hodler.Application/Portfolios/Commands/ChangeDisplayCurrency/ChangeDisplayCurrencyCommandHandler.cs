using Hodler.Application.Shared.Commands;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;

namespace Hodler.Application.Portfolios.Commands.ChangeDisplayCurrency;

public class ChangeDisplayCurrencyCommandHandler(
    IPortfolioQueryService portfolioQueryService,
    IPortfolioRepository portfolioRepository,
    ITransactionService transactionService
) : TransactionalCommandHandlerBase<ChangeDisplayCurrencyCommand, bool>(transactionService)
{
    protected override async Task<bool> HandleCommandAsync(
        ChangeDisplayCurrencyCommand request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);
        ArgumentNullException.ThrowIfNull(request.UserId);
        ArgumentNullException.ThrowIfNull(request.FiatCurrency);

        var portfolio = await portfolioQueryService.FindPortfolioAsync(request.UserId, cancellationToken);

        if (portfolio is null)
        {
            throw new InvalidOperationException($"Portfolio not found for user {request.UserId}");
        }

        var changed = portfolio.ChangeDisplayCurrency(request.FiatCurrency);

        if (changed)
            await portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return changed;
    }
}
