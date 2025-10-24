using Hodler.Domain.CryptoExchanges.Models;

namespace Hodler.Domain.Portfolios.Models.Transactions;

public interface ITransactionSource
{
    TransactionSourceType Type { get; }
    string? Identifier { get; }
    string? Name { get; }
    bool Is(CryptoExchangeName exchangeName);
}