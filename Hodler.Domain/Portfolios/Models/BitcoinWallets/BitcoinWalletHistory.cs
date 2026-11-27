namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

/// <summary>
/// The transaction history imported for a wallet and whether it covers the wallet's
/// complete on-chain history.
/// </summary>
/// <param name="Transactions">The imported transactions, newest first.</param>
/// <param name="IsComplete">
/// <c>true</c> when every on-chain transaction of the wallet addresses was imported, so the net of
/// the flows must equal the balance. <c>false</c> when the addresses have more history than the
/// configured import limit; the older flows are then aggregated from the on-chain statistics.
/// </param>
/// <param name="OnChainTransactionCount">Number of transactions the blockchain reports for the wallet addresses.</param>
public sealed record BitcoinWalletHistory(
    IReadOnlyCollection<BlockchainTransaction> Transactions,
    bool IsComplete,
    long OnChainTransactionCount
);
