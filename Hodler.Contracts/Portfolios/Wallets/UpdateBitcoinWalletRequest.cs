namespace Hodler.Contracts.Portfolios.Wallets;

/// <summary>
/// Request to rename a connected wallet and replace its avatar. The addresses, imported
/// history and investment flag stay untouched.
/// </summary>
/// <param name="Name">User-facing wallet name, 1-24 characters.</param>
/// <param name="Icon">Avatar icon code, an icon index or a <c>brand:</c> code.</param>
/// <param name="Color">Avatar color in hex (<c>#RRGGBB</c> or <c>#AARRGGBB</c>).</param>
public record UpdateBitcoinWalletRequest(string Name, string Icon, string Color);
