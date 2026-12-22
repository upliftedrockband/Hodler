namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

/// <summary>
/// Client-facing sync state derived from the last successful and failed sync times.
/// </summary>
public enum BitcoinWalletSyncStatus
{
    Syncing = 0,
    Synced = 1,
    Failed = 2,
}
