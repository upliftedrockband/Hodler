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
    BlockchainNetwork Network { get; }
    DateTimeOffset ConnectedDate { get; }
    DateTimeOffset? LastSynced { get; }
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

    IBitcoinWallet WithTransactions(IReadOnlyCollection<BlockchainTransaction> transactions);

    IBitcoinWallet ChangeDisplayCurrency(
        FiatCurrency newDisplayCurrency,
        IReadOnlyDictionary<DateOnly, FiatAmount> bitcoinPriceByDate
    );
}