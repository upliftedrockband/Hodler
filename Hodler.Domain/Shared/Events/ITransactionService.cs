namespace Hodler.Domain.Shared.Events;

public interface ITransactionService
{
    Task<ITransactionScope> BeginTransactionAsync(CancellationToken cancellationToken = default);
}