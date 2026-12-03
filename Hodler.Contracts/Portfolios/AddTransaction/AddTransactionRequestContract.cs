using Hodler.Contracts.Shared;
using Hodler.Domain.Portfolios.Models.Transactions;

namespace Hodler.Contracts.Portfolios.AddTransaction;

public class AddTransactionRequestContract
{
    public DateTimeOffset Timestamp { get; set; }
    public decimal BitcoinAmount { get; set; }
    public FiatAmountDto FiatAmount { get; set; } = null!;
    public TransactionType Type { get; set; }
    public TransactionSourceDto? TransactionSource { get; set; }
    public string? Note { get; set; }
}