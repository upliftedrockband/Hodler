using Hodler.Application.Shared.Commands;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.ChangeTaxExemptionPeriod;

public class ChangeTaxExemptionPeriodCommandHandler(
    IPortfolioQueryService portfolioQueryService,
    IPortfolioRepository portfolioRepository,
    ITransactionService transactionService,
    ILogger<ChangeTaxExemptionPeriodCommandHandler> logger
) : CommandHandler<ChangeTaxExemptionPeriodCommand, IResult>(transactionService, logger)
{
    protected override async Task<IResult> HandleCommandAsync(
        ChangeTaxExemptionPeriodCommand request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);
        ArgumentNullException.ThrowIfNull(request.UserId);

        var portfolio = await portfolioQueryService.FindPortfolioAsync(request.UserId, cancellationToken);

        if (portfolio is null)
        {
            throw new InvalidOperationException($"Portfolio not found for user {request.UserId}");
        }

        var previousHoldingPeriod = portfolio.TaxExemptionMinimumHoldingPeriod;
        var result = portfolio.ChangeTaxExemptionMinimumHoldingPeriod(request.NewHoldingPeriodInYears);

        if (result.IsSuccess && previousHoldingPeriod != request.NewHoldingPeriodInYears)
        {
            await portfolioRepository.StoreAsync(portfolio, cancellationToken);
        }

        return result;
    }
}
