using Hodler.Application.Portfolios.Services;
using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;

namespace Hodler.Application.Portfolios.Commands.RemoveTransaction;

public class RemoveTransactionCommandHandler(
    IPortfolioCommandService portfolioCommandService,
    ITransactionService transactionService
) : TransactionalCommandHandlerBase<RemoveTransactionCommand, IResult>(transactionService)
{
    protected override Task<IResult> HandleCommandAsync(
        RemoveTransactionCommand request,
        CancellationToken cancellationToken
    ) => portfolioCommandService.RemoveTransactionAsync(request, cancellationToken);
}