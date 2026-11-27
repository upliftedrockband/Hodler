using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Shared.Failures;

namespace Hodler.Domain.Portfolios.Failures;

/// <summary>
/// Returned when a display currency recalculation had no transaction to re-value, so callers know
/// there is nothing to persist or broadcast.
/// </summary>
public class NoTransactionsToRecalculateFailure : Failure
{
    public PortfolioId PortfolioId { get; }

    public NoTransactionsToRecalculateFailure(PortfolioId portfolioId)
    {
        ArgumentNullException.ThrowIfNull(portfolioId);

        PortfolioId = portfolioId;
    }
}
