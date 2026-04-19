using Hodler.Application.Portfolios.Services;
using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.AddTransaction;

public class AddTransactionCommandHandler(
    IPortfolioCommandService portfolioCommandService,
    ITransactionService transactionService,
    ILogger<AddTransactionCommandHandler> logger
) : CommandHandler<AddTransactionCommand, IResult>(transactionService, logger)
{
    protected override Task<IResult> HandleCommandAsync(
        AddTransactionCommand request,
        CancellationToken cancellationToken
    ) => portfolioCommandService.AddTransactionAsync(request, cancellationToken);
}