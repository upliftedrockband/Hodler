using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Services;

public interface IBitcoinBlockchainService
{
    /// <summary>
    /// Scans a watch-only wallet's address range up to the BIP44 gap limit and returns the
    /// addresses that have on-chain history. The descriptor's primary address is always included
    /// first so the wallet identity stays stable.
    /// </summary>
    /// <param name="descriptor">The descriptor or extended public key to derive addresses from.</param>
    Task<BitcoinAddresses> DiscoverAddressesAsync(
        WatchOnlyDescriptor descriptor,
        CancellationToken cancellationToken = default
    );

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
