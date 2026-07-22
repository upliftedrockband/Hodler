using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models.Transactions;

public record TransactionInfo(
    TransactionId Id,
    TransactionType Type,
    FiatAmount FiatAmount,
    BitcoinAmount BtcAmount,
    FiatAmount MarketPrice,
    DateTimeOffset Timestamp,
    ITransactionSource TransactionSource,
    string? Notes = null
)
{
    public FiatAmount TotalFiatAmount =>
        FiatAmount.Amount > 0 ? FiatAmount : MarketPrice * BtcAmount.Amount;
}