using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Shared.Results;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

public interface IBitcoinWallets : IReadOnlyCollection<IBitcoinWallet>
{
    Task<IResult<IBitcoinWallets>> SyncWalletAsync(
        BitcoinWalletId walletId,
        IBitcoinBlockchainService blockchainService,
        CancellationToken cancellationToken = default
    );

    IBitcoinWallets ApplySync(
        BitcoinWalletId walletId,
        BitcoinWalletSyncData data,
        DateTimeOffset syncedAt
    );

    IBitcoinWallets WithSyncRequested(
        BitcoinWalletId walletId,
        DateTimeOffset requestedAt
    );

    IBitcoinWallets WithSyncFailure(
        BitcoinWalletId walletId,
        DateTimeOffset failedAt,
        string failureCode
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