using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class BitcoinWalletSyncStatusTests
{
    private const string Address = "1BoatSLRHtKNngkdXEeobR76b53LETtpyT";

    [Fact]
    public void NewWallet_IsSyncingUntilTheFirstSuccess()
    {
        var wallet = CreateWallet();

        Assert.Equal(BitcoinWalletSyncStatus.Syncing, wallet.SyncStatus);
        Assert.Null(wallet.LastSynced);
    }

    [Fact]
    public void ApplySync_MarksSyncedAndClearsFailure()
    {
        var wallet = CreateWallet()
            .WithSyncFailure(DateTimeOffset.UtcNow.AddSeconds(-5), BitcoinWalletSyncFailureCodes.ProviderError);

        Assert.Equal(BitcoinWalletSyncStatus.Failed, wallet.SyncStatus);

        var synced = wallet.ApplySync(
            new BitcoinWalletSyncData(
                wallet.Addresses,
                BitcoinAmount.Zero,
                [],
                IsComplete: true,
                OnChainTransactionCount: 0
            ),
            DateTimeOffset.UtcNow
        );

        Assert.Equal(BitcoinWalletSyncStatus.Synced, synced.SyncStatus);
        Assert.Null(synced.LastSyncFailedAt);
        Assert.Null(synced.LastSyncFailureCode);
    }

    [Fact]
    public void FailureNewerThanTheLastSuccess_IsFailedUntilTheNextSuccess()
    {
        var syncedAt = DateTimeOffset.UtcNow.AddMinutes(-10);
        var synced = CreateWallet().ApplySync(
            new BitcoinWalletSyncData(
                BitcoinAddresses.From([Address]),
                BitcoinAmount.Zero,
                [],
                IsComplete: true,
                OnChainTransactionCount: 0
            ),
            syncedAt
        );

        Assert.Equal(BitcoinWalletSyncStatus.Synced, synced.SyncStatus);

        var failed = synced.WithSyncFailure(
            syncedAt.AddMinutes(1),
            BitcoinWalletSyncFailureCodes.HistoryMismatch
        );

        Assert.Equal(BitcoinWalletSyncStatus.Failed, failed.SyncStatus);
        Assert.Equal(BitcoinWalletSyncFailureCodes.HistoryMismatch, failed.LastSyncFailureCode);
        Assert.Equal(syncedAt, failed.LastSynced);
    }

    [Fact]
    public void OlderFailureDoesNotOverrideANewerSuccessfulSync()
    {
        var now = DateTimeOffset.UtcNow;
        var wallet = new BitcoinWallet(
            new BitcoinWalletId(Guid.NewGuid()),
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From([Address]),
            new WalletName("Wallet"),
            BlockchainNetwork.BitcoinMainnet,
            now,
            BitcoinAmount.Zero,
            [],
            lastSynced: now,
            lastSyncFailedAt: now.AddMinutes(-1),
            lastSyncFailureCode: BitcoinWalletSyncFailureCodes.ProviderError
        );

        Assert.Equal(BitcoinWalletSyncStatus.Synced, wallet.SyncStatus);
    }

    private static BitcoinWallet CreateWallet() =>
        new(
            new BitcoinWalletId(Guid.NewGuid()),
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From([Address]),
            new WalletName("Wallet"),
            BlockchainNetwork.BitcoinMainnet,
            DateTimeOffset.UtcNow,
            BitcoinAmount.Zero,
            []
        );
}
