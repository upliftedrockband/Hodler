using Hodler.Contracts.Shared;

namespace Hodler.Contracts.Portfolios.PortfolioSummary;

public record PortfolioTransactionsDto(
    Guid Id,
    IReadOnlyCollection<TransactionInfoDto> Transactions,
    decimal NetBtc,
    FiatAmountDto? NetFiatAmount
);