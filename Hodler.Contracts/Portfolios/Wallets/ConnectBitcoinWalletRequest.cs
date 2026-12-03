namespace Hodler.Contracts.Portfolios.Wallets;

/// <summary>
/// Request to connect a Bitcoin wallet. The first address is used as the wallet's primary
/// address; every address is persisted and indexed for transaction history. A watch-only wallet
/// may instead be connected by sending a single output descriptor or extended public key (for
/// example the BitBox app's <c>Descriptor (wpkh)</c>); the backend derives the addresses from it.
/// </summary>
/// <param name="Name">User-facing wallet name.</param>
/// <param name="Addresses">
/// Public wallet addresses, including change addresses, or a single watch-only
/// descriptor/extended public key.
/// </param>
/// <param name="Icon">Avatar icon code.</param>
/// <param name="Color">Avatar color in hex.</param>
/// <param name="TreatTransactionsAsInvestments">Whether wallet transactions count as buys/sells.</param>
/// <param name="Brand">
/// The wallet brand's mark (for example <c>brand:ledger</c>) when the client connected a branded
/// wallet, whether or not the chosen avatar is that mark. It is remembered so the logo can be
/// restored after a custom avatar replaces it. Omit it for manual address entry.
/// </param>
public record ConnectBitcoinWalletRequest(
    string Name,
    IReadOnlyCollection<string> Addresses,
    string Icon,
    string Color,
    bool TreatTransactionsAsInvestments = false,
    string? Brand = null
);
