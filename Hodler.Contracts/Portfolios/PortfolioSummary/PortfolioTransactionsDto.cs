using Hodler.Contracts.Shared;

namespace Hodler.Contracts.Portfolios.PortfolioSummary;

/// <param name="Id">Portfolio identifier.</param>
/// <param name="Transactions">Ledger rows, capped at the API's per-response limit.</param>
/// <param name="NetBtc">Net bitcoin held by the portfolio.</param>
/// <param name="NetFiatAmount">Net value in the portfolio's display currency.</param>
/// <param name="TotalTransactions">
/// Size of the stored ledger, which can exceed <paramref name="Transactions"/> when the response
/// was capped to keep a single request bounded.
/// </param>
/// <param name="Truncated">True when the ledger is larger than the returned page.</param>
public record PortfolioTransactionsDto(
    Guid Id,
    IReadOnlyCollection<TransactionInfoDto> Transactions,
    decimal NetBtc,
    FiatAmountDto? NetFiatAmount,
    int TotalTransactions = 0,
    bool Truncated = false
);
