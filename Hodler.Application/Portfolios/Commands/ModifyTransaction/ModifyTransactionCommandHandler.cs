using Hodler.Application.Portfolios.Services;
using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;

namespace Hodler.Application.Portfolios.Commands.ModifyTransaction;

public class ModifyTransactionCommandHandler(
    IPortfolioCommandService portfolioCommandService,
    ITransactionService transactionService
) : TransactionalCommandHandlerBase<ModifyTransactionCommand, IResult>(transactionService)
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