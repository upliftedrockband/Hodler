namespace Hodler.Contracts.Portfolios.Wallets;

public record BitcoinWalletDto(
    Guid Id,
    string WalletName,
    IReadOnlyCollection<string> Addresses,
    decimal Balance,
    DateTimeOffset ConnectedDate,
    DateTimeOffset? LastSynced,
    IReadOnlyCollection<BlockchainTransactionDto> Transactions,
    string Icon,
    string Color,
    bool TreatTransactionsAsInvestments
);