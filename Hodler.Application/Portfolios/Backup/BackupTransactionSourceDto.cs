using Hodler.Domain.Portfolios.Models.Transactions;

namespace Hodler.Application.Portfolios.Backup;

public class BackupTransactionSourceDto
{
    public TransactionSourceType Type { get; set; }
    public string? Identifier { get; set; }
    public string? Name { get; set; }
}
