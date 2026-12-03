using Hodler.Domain.Portfolios.Models.Transactions;

namespace Hodler.Application.Portfolios.Backup;

public class BackupTransactionDto
{
    public Guid Id { get; set; }
    public TransactionType Type { get; set; }
    public decimal FiatAmountInUsd { get; set; }
    public decimal BtcAmount { get; set; }
    public decimal MarketPriceInUsd { get; set; }
    public DateTimeOffset Timestamp { get; set; }
    public BackupTransactionSourceDto? Source { get; set; }
    public string? Note { get; set; }
}
