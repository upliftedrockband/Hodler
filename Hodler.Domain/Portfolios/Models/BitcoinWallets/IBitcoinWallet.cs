using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Shared.Results;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

public interface IBitcoinWallet
{
    BitcoinWalletId Id { get; }
    PortfolioId PortfolioId { get; }
    /// <summary>
    /// Every address that belongs to this wallet, including change addresses.
    /// </summary>
    BitcoinAddresses Addresses { get; }

    /// <summary>
    /// The watch-only descriptor or extended public key the wallet was imported from, when it
    /// was not connected by entering individual addresses.
    /// </summary>
    WatchOnlyDescriptor? Descriptor { get; }

    WalletName WalletName { get; }
    WalletAvatar Avatar { get; }

    /// <summary>
    /// The wallet brand's mark, kept even after the user replaces the avatar, so the original logo
    /// can be restored. Null for wallets without a brand mark (manual address entry).
    /// </summary>
    WalletIcon? Brand { get; }
    BlockchainNetwork Network { get; }
    DateTimeOffset ConnectedDate { get; }
    DateTimeOffset? LastSynced { get; }
    DateTimeOffset? LastSyncFailedAt { get; }
    string? LastSyncFailureCode { get; }

    /// <summary>
    /// When a sync was requested and has not produced a result yet. While set, the wallet is
    /// <see cref="BitcoinWalletSyncStatus.Syncing"/> regardless of the previous result.
    /// </summary>
    DateTimeOffset? SyncRequestedAt { get; }

    BitcoinWalletSyncStatus SyncStatus { get; }
    BitcoinAmount Balance { get; }
    IReadOnlyCollection<BlockchainTransaction> Transactions { get; }

    /// <summary>
    /// When enabled, received transactions are treated as buys and sent transactions as sells
    /// in portfolio value calculations.
    /// </summary>
    bool TreatTransactionsAsInvestments { get; }

    /// <summary>
    /// Re-imports the complete on-chain history for every wallet address and verifies
    /// that the received/sent flows add up to the current balance.
    /// </summary>
    /// <returns>
    /// A success result with the updated wallet, or a failure result when the history
    /// does not explain the balance.
    /// </returns>
    Task<IResult<IBitcoinWallet>> SyncAsync(
        IBitcoinBlockchainService blockchainService,
        CancellationToken cancellationToken = default
    );

    /// <summary>
    /// Fetches the balance and complete history without mutating this wallet, so the result can
    /// be applied to a freshly loaded aggregate.
    /// </summary>
    Task<IResult<BitcoinWalletSyncData>> FetchSyncDataAsync(
        IBitcoinBlockchainService blockchainService,
        CancellationToken cancellationToken = default
    );

    IBitcoinWallet ApplySync(BitcoinWalletSyncData data, DateTimeOffset syncedAt);

    IBitcoinWallet WithSyncRequested(DateTimeOffset requestedAt);

    IBitcoinWallet WithSyncFailure(DateTimeOffset failedAt, string failureCode);

    IBitcoinWallet WithTransactions(IReadOnlyCollection<BlockchainTransaction> transactions);

    /// <summary>
    /// Returns a copy of this wallet carrying a new user-facing name and avatar, keeping the
    /// addresses, balance, history and investment flag intact.
    /// </summary>
    IBitcoinWallet WithIdentity(WalletName walletName, WalletAvatar avatar);

    IBitcoinWallet ChangeDisplayCurrency(
        FiatCurrency newDisplayCurrency,
        IReadOnlyDictionary<DateOnly, FiatAmount> bitcoinPriceByDate
    );
}