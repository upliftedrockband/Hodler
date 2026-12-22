namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

/// <summary>
/// Non-sensitive failure codes persisted with a failed wallet sync. Never store provider error
/// messages, addresses, descriptors or URLs here.
/// </summary>
public static class BitcoinWalletSyncFailureCodes
{
    public const string ProviderError = "provider_error";
    public const string InvalidAddress = "invalid_address";
    public const string HistoryMismatch = "history_mismatch";
    public const string WalletNotConnected = "wallet_not_connected";
}
