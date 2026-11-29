using Hodler.Application.Portfolios.Backup;
using Hodler.Application.Portfolios.Commands.AddTransaction;
using Hodler.Application.Portfolios.Commands.ModifyTransaction;
using Hodler.Application.Portfolios.Commands.RemoveTransaction;
using Hodler.Application.Portfolios.Commands.UpdateTransactionNote;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;

namespace Hodler.Application.Portfolios.Services;

public interface IPortfolioCommandService
{
    Task<IResult> AddTransactionAsync(AddTransactionCommand request, CancellationToken cancellationToken = default);
    Task<IResult> RemoveTransactionAsync(RemoveTransactionCommand request, CancellationToken cancellationToken = default);
    Task<IResult> ModifyTransactionAsync(ModifyTransactionCommand request, CancellationToken cancellationToken = default);
    Task<IResult> UpdateTransactionNoteAsync(UpdateTransactionNoteCommand request, CancellationToken cancellationToken = default);
    Task<IResult> ImportTransactionsAsync(UserId userId, IReadOnlyCollection<BackupTransactionDto> transactions, CancellationToken cancellationToken = default);
}