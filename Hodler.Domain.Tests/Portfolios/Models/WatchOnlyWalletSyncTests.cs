using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class WatchOnlyWalletSyncTests
{
    private const string Xpub =
        "xpub6CatWdiZiodmUeTDp8LT5or8nmbKNcuyvz7WyksVFkKB4RHwCD3XyuvPEbvqAQY3rAPshWcMLoP2fMFMKHPJ4ZeZXYVUhLv1VMrjPC7PW6V";

    private static readonly WatchOnlyDescriptor Descriptor = WatchOnlyDescriptor.Parse(Xpub);

    [Fact]
    public void ConnectBitcoinWallet_WithDescriptor_StoresItAndUsesThePrimaryAddress()
    {
        var portfolio = CreatePortfolio();

        var result = portfolio.ConnectBitcoinWallet(
            BitcoinAddresses.From([Descriptor.PrimaryAddress]),
            new WalletName("BitBox Wallet"),
            descriptor: Descriptor
        );

        Assert.True(result.IsSuccess);
        var wallet = Assert.Single(portfolio.BitcoinWallets);
        Assert.Same(Descriptor, wallet.Descriptor);
        Assert.Equal(Descriptor.PrimaryAddress, wallet.Addresses.Primary.Value);
    }

    [Fact]
    public void ConnectBitcoinWallet_WithAlreadyConnectedDescriptor_Fails()
    {
        var portfolio = CreatePortfolio();
        portfolio.ConnectBitcoinWallet(
            BitcoinAddresses.From([Descriptor.PrimaryAddress]),
            new WalletName("BitBox Wallet"),
            descriptor: Descriptor
        );

        var result = portfolio.ConnectBitcoinWallet(
            BitcoinAddresses.From([Descriptor.PrimaryAddress]),
            new WalletName("Second BitBox Wallet"),
            descriptor: Descriptor
        );

        Assert.False(result.IsSuccess);
        Assert.Single(portfolio.BitcoinWallets);
    }

    [Fact]
    public async Task SyncAsync_WithDescriptor_UsesAndPersistsTheDiscoveredAddresses()
    {
        var discovered = BitcoinAddresses.From(
            [
                Descriptor.DeriveAddress(0, 0),
                Descriptor.DeriveAddress(0, 1),
                Descriptor.DeriveAddress(1, 0),
            ]
        );
        var blockchain = new RecordingBlockchainService(discovered);
        var wallet = BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From([Descriptor.PrimaryAddress]),
            new WalletName("BitBox Wallet"),
            descriptor: Descriptor
        );

        var result = await wallet.SyncAsync(blockchain);

        Assert.True(result.IsSuccess);
        Assert.Equal(1, blockchain.DiscoverCalls);
        Assert.Same(Descriptor, result.Value.Descriptor);
        Assert.Equal(
            discovered.Select(address => address.Value),
            result.Value.Addresses.Select(address => address.Value)
        );
        Assert.Same(discovered, blockchain.BalanceAddresses);
        Assert.Same(discovered, blockchain.TransactionAddresses);
    }

    [Fact]
    public async Task SyncAsync_WithoutDescriptor_DoesNotDiscoverAddresses()
    {
        var addresses = BitcoinAddresses.From([Descriptor.PrimaryAddress]);
        var blockchain = new RecordingBlockchainService(
            BitcoinAddresses.From([Descriptor.DeriveAddress(0, 1)])
        );
        var wallet = BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            addresses,
            new WalletName("Wallet")
        );

        var result = await wallet.SyncAsync(blockchain);

        Assert.True(result.IsSuccess);
        Assert.Equal(0, blockchain.DiscoverCalls);
        Assert.Equal(addresses, blockchain.BalanceAddresses);
        Assert.Equal(addresses, blockchain.TransactionAddresses);
    }

    private static Portfolio CreatePortfolio() =>
        new(new PortfolioId(Guid.NewGuid()), new ManualTransactions([]), new UserId(Guid.NewGuid()));

    private sealed class RecordingBlockchainService(BitcoinAddresses discovered)
        : IBitcoinBlockchainService
    {
        public int DiscoverCalls { get; private set; }
        public BitcoinAddresses? BalanceAddresses { get; private set; }
        public BitcoinAddresses? TransactionAddresses { get; private set; }

        public Task<BitcoinAddresses> DiscoverAddressesAsync(
            WatchOnlyDescriptor descriptor,
            CancellationToken cancellationToken = default
        )
        {
            DiscoverCalls++;
            return Task.FromResult(discovered);
        }

        public Task<BitcoinAmount> GetCurrentBalanceAsync(
            BitcoinAddresses walletAddresses,
            CancellationToken cancellationToken = default
        )
        {
            BalanceAddresses = walletAddresses;
            return Task.FromResult(BitcoinAmount.Zero);
        }

        public Task<BitcoinWalletHistory> GetTransactionsAsync(
            IBitcoinWallet wallet,
            CancellationToken cancellationToken = default
        )
        {
            TransactionAddresses = wallet.Addresses;
            return Task.FromResult(new BitcoinWalletHistory([], true, 0));
        }
    }
}
