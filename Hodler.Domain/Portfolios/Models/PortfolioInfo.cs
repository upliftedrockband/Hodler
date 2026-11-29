using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models;

/// <summary>
/// The portfolio ledger as presented to clients: every row to display plus the ledger metrics
/// that belong with it.
/// </summary>
/// <remarks>
/// <see cref="Transactions"/> contains manual transactions and the on-chain transactions of every
/// connected wallet so the client can render one complete ledger. Wallet transactions only affect
/// <see cref="NetBtc"/> and <see cref="NetFiatAmount"/> when the wallet opted into
/// <c>TreatTransactionsAsInvestments</c>; otherwise they are display-only. This prevents double
/// counting when an exchange purchase is also held in a connected wallet.
/// </remarks>
public class PortfolioInfo
{
    public PortfolioId Id { get; }
    public IReadOnlyCollection<TransactionInfo> Transactions { get; }
    public decimal NetBtc { get; }
    public FiatAmount? NetFiatAmount { get; }

    public PortfolioInfo(
        PortfolioId id,
        IReadOnlyCollection<TransactionInfo> transactions,
        decimal netBtc = 0,
        FiatAmount? netFiatAmount = null
    )
    {
        ArgumentNullException.ThrowIfNull(id);
        ArgumentNullException.ThrowIfNull(transactions);

        Id = id;
        Transactions = transactions;
        NetBtc = netBtc;
        NetFiatAmount = netFiatAmount;
    }
}
