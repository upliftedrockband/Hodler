namespace Hodler.Contracts.Portfolios.Wallets;

/// <summary>
/// Request to connect a Bitcoin wallet. The first address is used as the wallet's primary
/// address; every address is persisted and indexed for transaction history.
/// </summary>
/// <param name="Name">User-facing wallet name.</param>
/// <param name="Addresses">Public wallet addresses, including change addresses.</param>
/// <param name="Icon">Avatar icon code.</param>
/// <param name="Color">Avatar color in hex.</param>
/// <param name="TreatTransactionsAsInvestments">Whether wallet transactions count as buys/sells.</param>
public record ConnectBitcoinWalletRequest(
    string Name,
    IReadOnlyCollection<string> Addresses,
    string Icon,
    string Color,
    bool TreatTransactionsAsInvestments = false
);
