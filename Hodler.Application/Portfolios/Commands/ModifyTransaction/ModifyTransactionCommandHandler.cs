using Hodler.Application.Portfolios.Services;
using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.ModifyTransaction;

public class ModifyTransactionCommandHandler(
    IPortfolioCommandService portfolioCommandService,
    ITransactionService transactionService,
    ILogger<ModifyTransactionCommandHandler> logger
) : CommandHandler<ModifyTransactionCommand, IResult>(transactionService, logger)
{
    protected override async Task<IResult> HandleCommandAsync(
        ModifyTransactionCommand request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);
        return await portfolioCommandService.ModifyTransactionAsync(request, cancellationToken);
    }
}