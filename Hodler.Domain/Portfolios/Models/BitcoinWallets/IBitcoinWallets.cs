using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

public interface IBitcoinWallets : IReadOnlyCollection<IBitcoinWallet>
{
    Task<IBitcoinWallets> ConnectWalletAsync(
        PortfolioId id,
        BitcoinAddress address,
        WalletName walletName,
        IBitcoinBlockchainService blockchainService,
        WalletAvatar? avatar = null,
        bool treatTransactionsAsInvestments = false,
        CancellationToken cancellationToken = default
    );

    Task<SyncResult<IBitcoinWallets>> SyncWalletAsync(
        BitcoinWalletId walletId,
        IBitcoinBlockchainService blockchainService,
        CancellationToken cancellationToken = default
    );

    Task<IBitcoinWallets> ChangeDisplayCurrencyAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        FiatCurrency newDisplayCurrency,
        CancellationToken cancellationToken = default
    );

    IBitcoinWallets Disconnect(BitcoinWalletId walletId);

    IBitcoinWallet? FindById(BitcoinWalletId walletId);

    bool AlreadyConnected(BitcoinAddress address);

    bool AlreadyConnected(BitcoinWalletId walletId);
}