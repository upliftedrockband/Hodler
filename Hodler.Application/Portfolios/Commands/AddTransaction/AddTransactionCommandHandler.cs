using Hodler.Application.Portfolios.Services;
using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;

namespace Hodler.Application.Portfolios.Commands.AddTransaction;

public class AddTransactionCommandHandler(
    IPortfolioCommandService portfolioCommandService,
    ITransactionService transactionService
) : TransactionalCommandHandlerBase<AddTransactionCommand, IResult>(transactionService)
{
    protected override Task<IResult> HandleCommandAsync(
        AddTransactionCommand request,
        CancellationToken cancellationToken
    ) => portfolioCommandService.AddTransactionAsync(request, cancellationToken);
}