using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Services;

public interface IBitcoinBlockchainService
{
    Task<IReadOnlyCollection<BlockchainTransaction>> GetTransactionsAsync(
        IBitcoinWallet wallet,
        CancellationToken cancellationToken = default
    );

    Task<BitcoinAmount> GetCurrentBalanceAsync(
        BitcoinAddresses walletAddresses,
        CancellationToken cancellationToken = default
    );
}