using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Events;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class BitcoinAddressesTests
{
    private const string AddressA = "1BoatSLRHtKNngkdXEeobR76b53LETtpyT";
    private const string AddressB = "1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa";
    private const string AddressC = "3J98t1WpEZ73CNmQviecrnyiWrnqRhWNLy";

    [Fact]
    public void Constructor_RemovesDuplicatesAndKeepsTheFirstAddressAsPrimary()
    {
        var addresses = new BitcoinAddresses(
        [
            new BitcoinAddress(AddressA),
            new BitcoinAddress(AddressB),
            new BitcoinAddress(AddressA),
        ]);

        Assert.Equal(2, addresses.Count);
        Assert.Equal(AddressA, addresses.Primary.Value);
        Assert.Equal([AddressA, AddressB], addresses.Select(address => address.Value));
    }

    [Fact]
    public void From_TrimsWhitespaceBeforeDeduplicating()
    {
        var addresses = BitcoinAddresses.From([$"  {AddressA}  ", AddressA]);

        Assert.Single(addresses);
        Assert.Equal(AddressA, addresses.Primary.Value);
    }

    [Fact]
    public void Constructor_ThrowsWhenTheSetIsEmpty()
    {
        Assert.Throws<ArgumentException>(() => new BitcoinAddresses([]));
    }

    [Fact]
    public void Constructor_ThrowsWhenTheSetExceedsTheLimit()
    {
        const string base58 = "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz";
        var addresses = Enumerable
            .Range(0, BitcoinAddresses.MaxAddresses + 1)
            .Select(index => new BitcoinAddress(
                "1BoatSLRHtKNngkdXEeobR76b53LETtpy"
                + base58[index / base58.Length]
                + base58[index % base58.Length]
            ))
            .ToList();

        Assert.Throws<ArgumentException>(() => new BitcoinAddresses(addresses));
    }

    [Fact]
    public void ContainsAddress_RequiresAnExactAddressMatch()
    {
        var addresses = new BitcoinAddresses([new BitcoinAddress(AddressA)]);

        Assert.True(addresses.ContainsAddress(new BitcoinAddress(AddressA)));
        Assert.False(
            addresses.ContainsAddress(
                new BitcoinAddress(AddressA[..^1] + (AddressA[^1] == 'U' ? 'V' : 'U'))
            )
        );
    }

    [Fact]
    public void ConnectBitcoinWallet_WithMultipleAddresses_StoresAllAndUsesFirstAsPrimary()
    {
        var portfolio = CreatePortfolio();
        var addresses = new BitcoinAddresses(
        [
            new BitcoinAddress(AddressA),
            new BitcoinAddress(AddressB),
        ]);

        var result = portfolio.ConnectBitcoinWallet(addresses, new WalletName("Wallet"));

        Assert.True(result.IsSuccess);
        var wallet = Assert.Single(portfolio.BitcoinWallets);
        Assert.Equal(AddressA, wallet.Addresses.Primary.Value);
        Assert.Equal([AddressA, AddressB], wallet.Addresses.Select(address => address.Value));

        Assert.True(portfolio.DomainEventQueue.TryDequeueDomainEvent(out var domainEvent));
        var connected = Assert.IsType<BitcoinWalletConnected>(domainEvent);
        Assert.Equal(wallet.Id, connected.BitcoinWalletId);
        Assert.IsAssignableFrom<IQueuedDomainEvent>(connected);
    }

    [Fact]
    public void ConnectBitcoinWallet_WhenAnyAddressIsAlreadyConnected_ReturnsFailure()
    {
        var portfolio = CreatePortfolio();

        var first = portfolio.ConnectBitcoinWallet(
            new BitcoinAddresses(
            [
                new BitcoinAddress(AddressA),
                new BitcoinAddress(AddressB),
            ]),
            new WalletName("First")
        );
        Assert.True(first.IsSuccess);

        var second = portfolio.ConnectBitcoinWallet(
            new BitcoinAddresses(
            [
                new BitcoinAddress(AddressC),
                new BitcoinAddress(AddressB),
            ]),
            new WalletName("Second")
        );

        Assert.False(second.IsSuccess);
        var failure = Assert.IsType<BitcoinWalletAlreadyExistsFailure>(
            Assert.Single(second.Failures)
        );
        Assert.Equal(AddressB, failure.Address.Value);
        Assert.Single(portfolio.BitcoinWallets);
    }

    [Fact]
    public async Task SyncAsync_AlwaysRefreshesTheFullHistory()
    {
        var wallet = BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From([AddressA]),
            new WalletName("Wallet")
        );
        var blockchain = new SpyBitcoinBlockchainService(wallet);

        var syncResult = await wallet.SyncAsync(blockchain);

        Assert.True(syncResult.IsSuccess);
        var synced = syncResult.Value;
        Assert.Equal(1, blockchain.TransactionCalls);
        Assert.Equal(2, synced.Transactions.Count);

        var secondSync = await synced.SyncAsync(blockchain);

        Assert.True(secondSync.IsSuccess);
        Assert.Equal(2, blockchain.TransactionCalls);
    }

    [Fact]
    public async Task SyncAsync_WhenHistoryDoesNotExplainTheBalance_ReturnsFailure()
    {
        var wallet = BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From([AddressA]),
            new WalletName("Wallet")
        );
        var blockchain = new MismatchedBitcoinBlockchainService(wallet);

        var syncResult = await wallet.SyncAsync(blockchain);

        Assert.False(syncResult.IsSuccess);
        var failure = Assert.IsType<BitcoinWalletHistoryMismatchFailure>(
            Assert.Single(syncResult.Failures)
        );
        Assert.Equal(0m, failure.Balance);
        Assert.Equal(1m, failure.Flows);
        Assert.Contains("does not add up to its balance", failure.Message);
    }

    [Fact]
    public async Task SyncAsync_WhenImportIsBounded_AcceptsTheWalletWithoutReconciling()
    {
        // A busy address imports its newest transactions only; the portfolio aggregates
        // the older net from the on-chain statistics instead of failing the sync.
        var wallet = BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From([AddressA]),
            new WalletName("Wallet")
        );
        var blockchain = new IncompleteBitcoinBlockchainService(onChainTransactionCount: 67_504);

        var syncResult = await wallet.SyncAsync(blockchain);

        Assert.True(syncResult.IsSuccess);
        Assert.Equal(57.7120998m, syncResult.Value.Balance.Amount);
        Assert.Empty(syncResult.Value.Transactions);
    }

    private static Portfolio CreatePortfolio() =>
        new(new PortfolioId(Guid.NewGuid()), new ManualTransactions([]), new UserId(Guid.NewGuid()));

    private sealed class StubBitcoinBlockchainService : IBitcoinBlockchainService
    {
        public Task<BitcoinWalletHistory> GetTransactionsAsync(
            IBitcoinWallet wallet,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(new BitcoinWalletHistory([], true, 0));

        public Task<BitcoinAddresses> DiscoverAddressesAsync(
            WatchOnlyDescriptor descriptor,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(BitcoinAddresses.From([descriptor.PrimaryAddress]));

        public Task<BitcoinAmount> GetCurrentBalanceAsync(
            BitcoinAddresses walletAddresses,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(BitcoinAmount.Zero);
    }

    private sealed class StubHistoricalBitcoinPriceProvider : IHistoricalBitcoinPriceProvider
    {
        public Task<IBitcoinPrice> GetHistoricalPriceOnDateAsync(
            FiatCurrency fiatCurrency,
            DateOnly date,
            CancellationToken cancellationToken = default
        ) => Task.FromResult<IBitcoinPrice>(new StubBitcoinPrice(date, fiatCurrency));

        public Task<Dictionary<DateOnly, IBitcoinPrice>> GetHistoricalPriceOfDateIntervalAsync(
            FiatCurrency fiatCurrency,
            DateOnly startDate,
            DateOnly endDate,
            CancellationToken cancellationToken = default
        )
        {
            var prices = new Dictionary<DateOnly, IBitcoinPrice>();
            for (var date = startDate; date <= endDate; date = date.AddDays(1))
                prices[date] = new StubBitcoinPrice(date, fiatCurrency);

            return Task.FromResult(prices);
        }

        private sealed record StubBitcoinPrice(DateOnly Date, FiatCurrency Currency) : IBitcoinPrice
        {
            public FiatAmount Price => FiatAmount.Zero(Currency);
            public FiatAmount? Open => null;
            public FiatAmount? High => null;
            public FiatAmount? Low => null;
            public FiatAmount Close => Price;
            public FiatAmount? Volume => null;

            public bool Equals(IBitcoinPrice? other) =>
                other is not null && Date == other.Date && Equals(Currency, other.Currency);

            public void OnBeforeStore()
            {
            }

            public void OnAfterStore()
            {
            }

            public DomainEventQueue DomainEventQueue { get; } = new();
        }
    }

    private sealed class SpyBitcoinBlockchainService(IBitcoinWallet wallet) : IBitcoinBlockchainService
    {
        public int TransactionCalls { get; private set; }

        public Task<BitcoinWalletHistory> GetTransactionsAsync(
            IBitcoinWallet currentWallet,
            CancellationToken cancellationToken = default
        )
        {
            TransactionCalls++;
            return Task.FromResult(
                new BitcoinWalletHistory(
                    [
                        CreateTransaction(wallet, TransactionType.Received, AddressC, AddressA),
                        CreateTransaction(wallet, TransactionType.Sent, AddressA, AddressC),
                    ],
                    true,
                    2
                )
            );
        }

        public Task<BitcoinAddresses> DiscoverAddressesAsync(
            WatchOnlyDescriptor descriptor,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(BitcoinAddresses.From([descriptor.PrimaryAddress]));

        public Task<BitcoinAmount> GetCurrentBalanceAsync(
            BitcoinAddresses walletAddresses,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(BitcoinAmount.Zero);

        internal static BlockchainTransaction CreateTransaction(
            IBitcoinWallet owner,
            TransactionType type,
            string fromAddress,
            string toAddress
        ) =>
            new(
                TransactionHash: new TransactionHash(Guid.NewGuid().ToString("N")),
                Status: BlockchainTransactionStatus.Confirmed,
                FromAddress: new BitcoinAddress(fromAddress),
                ToAddress: new BitcoinAddress(toAddress),
                FiatFee: FiatAmount.ZeroUsDollars,
                BitcoinWalletId: owner.Id,
                PortfolioId: owner.PortfolioId,
                TransactionId: new TransactionId(Guid.NewGuid()),
                Type: type,
                FiatAmountInUsd: new FiatAmount(50_000m, FiatCurrency.UsDollar),
                BtcAmount: new BitcoinAmount(1m),
                Timestamp: new DateTimeOffset(2025, 1, 1, 12, 0, 0, TimeSpan.Zero),
                MarketPriceInUsd: new FiatAmount(50_000m, FiatCurrency.UsDollar),
                TransactionSource: TransactionSource.FromWallet(owner.Id, owner.WalletName.Value),
                FiatAmountInDisplayCurrency: new FiatAmount(50_000m, FiatCurrency.UsDollar)
            );
    }

    private sealed class IncompleteBitcoinBlockchainService(long onChainTransactionCount)
        : IBitcoinBlockchainService
    {
        public Task<BitcoinWalletHistory> GetTransactionsAsync(
            IBitcoinWallet currentWallet,
            CancellationToken cancellationToken = default
        ) =>
            Task.FromResult(
                new BitcoinWalletHistory([], false, onChainTransactionCount)
            );

        public Task<BitcoinAddresses> DiscoverAddressesAsync(
            WatchOnlyDescriptor descriptor,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(BitcoinAddresses.From([descriptor.PrimaryAddress]));

        public Task<BitcoinAmount> GetCurrentBalanceAsync(
            BitcoinAddresses walletAddresses,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(new BitcoinAmount(57.7120998m));
    }

    private sealed class MismatchedBitcoinBlockchainService(IBitcoinWallet wallet)
        : IBitcoinBlockchainService
    {
        public Task<BitcoinWalletHistory> GetTransactionsAsync(
            IBitcoinWallet currentWallet,
            CancellationToken cancellationToken = default
        ) =>
            Task.FromResult(
                new BitcoinWalletHistory(
                    [
                        SpyBitcoinBlockchainService.CreateTransaction(
                            wallet,
                            TransactionType.Received,
                            AddressC,
                            AddressA
                        ),
                    ],
                    true,
                    1
                )
            );

        public Task<BitcoinAddresses> DiscoverAddressesAsync(
            WatchOnlyDescriptor descriptor,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(BitcoinAddresses.From([descriptor.PrimaryAddress]));

        public Task<BitcoinAmount> GetCurrentBalanceAsync(
            BitcoinAddresses walletAddresses,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(BitcoinAmount.Zero);
    }
}
