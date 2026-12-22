using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

/// <summary>
/// The result of fetching a wallet's complete history from the blockchain. Fetching performs
/// network I/O and does not mutate the portfolio aggregate; the data is applied to a freshly
/// reloaded aggregate afterwards so concurrent edits are not overwritten.
/// </summary>
public sealed record BitcoinWalletSyncData(
    BitcoinAddresses Addresses,
    BitcoinAmount Balance,
    IReadOnlyCollection<BlockchainTransaction> Transactions,
    bool IsComplete,
    long OnChainTransactionCount
);
