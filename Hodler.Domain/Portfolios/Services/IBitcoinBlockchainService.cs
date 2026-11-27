using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Services;

public interface IBitcoinBlockchainService
{
    /// <summary>
    /// Imports the on-chain transaction history of every wallet address.
    /// </summary>
    /// <returns>
    /// The imported transactions plus a flag telling whether the history is complete. An
    /// incomplete history must never be reconciled against the balance.
    /// </returns>
    Task<BitcoinWalletHistory> GetTransactionsAsync(
        IBitcoinWallet wallet,
        CancellationToken cancellationToken = default
    );

    Task<BitcoinAmount> GetCurrentBalanceAsync(
        BitcoinAddresses walletAddresses,
        CancellationToken cancellationToken = default
    );
}
