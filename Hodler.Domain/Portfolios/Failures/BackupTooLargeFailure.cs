using Hodler.Domain.Shared.Failures;

namespace Hodler.Domain.Portfolios.Failures;

public class BackupTooLargeFailure(int maxTransactions) : Failure
{
    public int MaxTransactions { get; } = maxTransactions;
}
