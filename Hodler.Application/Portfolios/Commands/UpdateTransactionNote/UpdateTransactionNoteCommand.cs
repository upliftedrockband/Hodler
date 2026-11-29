using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Portfolios.Commands.UpdateTransactionNote;

/// <summary>
/// Updates only the note of a manual or on-chain wallet transaction. Financial fields stay
/// untouched, which lets users annotate imported blockchain history without inventing a manual
/// transaction that would skew the portfolio metrics.
/// </summary>
public class UpdateTransactionNoteCommand : IRequest<IResult>
{
    public TransactionId TransactionId { get; }
    public UserId UserId { get; }
    public string? Note { get; }

    public UpdateTransactionNoteCommand(TransactionId transactionId, UserId userId, string? note)
    {
        ArgumentNullException.ThrowIfNull(transactionId);
        ArgumentNullException.ThrowIfNull(userId);

        TransactionId = transactionId;
        UserId = userId;
        Note = note;
    }
}
