using Hodler.Application.Shared.Commands;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.ChangeDisplayCurrency;

public class ChangeDisplayCurrencyCommandHandler(
    IPortfolioQueryService portfolioQueryService,
    IPortfolioRepository portfolioRepository,
    ITransactionService transactionService,
    ILogger<ChangeDisplayCurrencyCommandHandler> logger
) : CommandHandler<ChangeDisplayCurrencyCommand, IResult<bool>>(transactionService, logger)
{
    protected override async Task<IResult<bool>> HandleCommandAsync(
        ChangeDisplayCurrencyCommand request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);
        ArgumentNullException.ThrowIfNull(request.UserId);
        ArgumentNullException.ThrowIfNull(request.FiatCurrency);

        var portfolio = await portfolioQueryService.FindPortfolioAsync(request.UserId, cancellationToken);

        if (portfolio is null)
            return new FailureResult<bool>(new NoPortfolioFoundForUserFailure(request.UserId));

        var changed = portfolio.ChangeDisplayCurrency(request.FiatCurrency);

        if (changed)
            await portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return new SuccessResult<bool>(changed);
    }
}