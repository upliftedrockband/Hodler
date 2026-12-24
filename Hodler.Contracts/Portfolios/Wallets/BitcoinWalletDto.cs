using Hodler.Domain.Portfolios.Models.BitcoinWallets;

namespace Hodler.Contracts.Portfolios.Wallets;

/// <summary>
/// A connected Bitcoin wallet.
/// </summary>
/// <param name="Id">Wallet identifier.</param>
/// <param name="WalletName">User-facing wallet name.</param>
/// <param name="Addresses">Every address of the wallet; the first one is the primary address.</param>
/// <param name="Balance">Current on-chain balance.</param>
/// <param name="ConnectedDate">When the wallet was connected.</param>
/// <param name="LastSynced">When the history was last imported.</param>
/// <param name="SyncStatus">Syncing while a request is pending or until the first success, Failed when the last failure is newer than the last success, otherwise Synced.</param>
/// <param name="SyncFailureCode">Non-sensitive code of the latest failed sync, such as invalid_address or history_mismatch.</param>
/// <param name="Transactions">
/// The most recent transactions. Busy addresses can hold tens of thousands of transactions, so the
/// payload is capped; <paramref name="TotalTransactionCount"/> carries the full count.
/// </param>
/// <param name="Icon">Avatar icon code.</param>
/// <param name="Color">Avatar color in hex.</param>
/// <param name="Brand">
/// The wallet brand's official mark, kept after the user replaces the avatar so the client can
/// offer it again. Null for wallets without a brand mark.
/// </param>
/// <param name="TreatTransactionsAsInvestments">Whether wallet transactions count as buys/sells.</param>
/// <param name="TotalTransactionCount">Number of transactions imported for the wallet.</param>
public record BitcoinWalletDto(
    Guid Id,
    string WalletName,
    IReadOnlyCollection<string> Addresses,
    decimal Balance,
    DateTimeOffset ConnectedDate,
    DateTimeOffset? LastSynced,
    BitcoinWalletSyncStatus SyncStatus,
    string? SyncFailureCode,
    IReadOnlyCollection<BlockchainTransactionDto> Transactions,
    string Icon,
    string Color,
    string? Brand,
    bool TreatTransactionsAsInvestments,
    int TotalTransactionCount
);
