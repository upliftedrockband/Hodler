using Hodler.Application.Portfolios.Services;
using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.UpdateTransactionNote;

public class UpdateTransactionNoteCommandHandler(
    IPortfolioCommandService portfolioCommandService,
    ITransactionService transactionService,
    ILogger<UpdateTransactionNoteCommandHandler> logger
) : CommandHandler<UpdateTransactionNoteCommand, IResult>(transactionService, logger)
{
    protected override Task<IResult> HandleCommandAsync(
        UpdateTransactionNoteCommand request,
        CancellationToken cancellationToken
    ) => portfolioCommandService.UpdateTransactionNoteAsync(request, cancellationToken);
}
