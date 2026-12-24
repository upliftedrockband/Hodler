using Hodler.Application.Portfolios.EventHandler;
using Hodler.Application.Portfolios.Services;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Events;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Portfolios;

public class BitcoinWalletConnectedEventHandlerTests
{
    private const string Address = "1BoatSLRHtKNngkdXEeobR76b53LETtpyT";

    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly BitcoinWalletId _walletId = new(Guid.NewGuid());

    [Fact]
    public async Task HandleAsync_ImportsHistoryStoresTheWalletAndBroadcastsTheSummary()
    {
        var portfolio = CreatePortfolio();
        var repository = new RecordingPortfolioRepository(portfolio);
        var broadcaster = new RecordingPortfolioSummaryBroadcaster();
        var blockchain = new StubBlockchainService(
            balance: 1m,
            CreateTransaction(_walletId, _portfolioId, TransactionType.Received, 1m)
        );
        var handler = CreateHandler(repository, blockchain, broadcaster);

        await handler.HandleAsync(new BitcoinWalletConnected(_portfolioId, _walletId));

        Assert.Same(portfolio, repository.Stored);
        var wallet = Assert.Single(portfolio.BitcoinWallets);
        Assert.Equal(1m, wallet.Balance.Amount);
        Assert.Equal(BitcoinWalletSyncStatus.Synced, wallet.SyncStatus);
        var transaction = Assert.Single(wallet.Transactions);
        Assert.Equal(TransactionType.Received, transaction.Type);
        // Display-only wallet transactions do not change the summary or chart.
        Assert.Empty(broadcaster.PushedPortfolioIds);
        Assert.Empty(broadcaster.PushedChartUpdatedPortfolioIds);
        // One push when the import starts (Syncing) and one when it finishes.
        Assert.Equal([_portfolioId, _portfolioId], broadcaster.PushedWalletsUpdatedPortfolioIds);
    }

    [Fact]
    public async Task HandleAsync_WithInvestmentWallet_BroadcastsSummaryAndChartRefresh()
    {
        var portfolio = CreatePortfolio(treatTransactionsAsInvestments: true);
        var repository = new RecordingPortfolioRepository(portfolio);
        var broadcaster = new RecordingPortfolioSummaryBroadcaster();
        var blockchain = new StubBlockchainService(
            balance: 1m,
            CreateTransaction(_walletId, _portfolioId, TransactionType.Received, 1m)
        );
        var handler = CreateHandler(repository, blockchain, broadcaster);

        await handler.HandleAsync(new BitcoinWalletConnected(_portfolioId, _walletId));

        Assert.Equal(BitcoinWalletSyncStatus.Synced, Assert.Single(portfolio.BitcoinWallets).SyncStatus);
        Assert.Equal([_portfolioId], broadcaster.PushedPortfolioIds);
        Assert.Equal([_portfolioId], broadcaster.PushedChartUpdatedPortfolioIds);
        Assert.Equal([_portfolioId, _portfolioId], broadcaster.PushedWalletsUpdatedPortfolioIds);
    }

    [Fact]
    public async Task HandleAsync_WithMismatchedHistory_MarksTheWalletFailedAndThrows()
    {
        var portfolio = CreatePortfolio();
        var repository = new RecordingPortfolioRepository(portfolio);
        var broadcaster = new RecordingPortfolioSummaryBroadcaster();
        var blockchain = new StubBlockchainService(
            balance: 0m,
            CreateTransaction(_walletId, _portfolioId, TransactionType.Received, 1m)
        );
        var handler = CreateHandler(repository, blockchain, broadcaster);

        await Assert.ThrowsAnyAsync<DomainException>(
            () => handler.HandleAsync(new BitcoinWalletConnected(_portfolioId, _walletId))
        );

        Assert.NotNull(repository.Stored);
        var wallet = Assert.Single(portfolio.BitcoinWallets);
        Assert.Equal(BitcoinWalletSyncStatus.Failed, wallet.SyncStatus);
        Assert.Equal(BitcoinWalletSyncFailureCodes.HistoryMismatch, wallet.LastSyncFailureCode);
        Assert.Empty(broadcaster.PushedPortfolioIds);
        // Start-of-import push plus the failure push.
        Assert.Equal([_portfolioId, _portfolioId], broadcaster.PushedWalletsUpdatedPortfolioIds);
    }

    [Fact]
    public async Task HandleAsync_WhenImportIsBounded_StoresTheWalletAndBroadcasts()
    {
        var portfolio = CreatePortfolio();
        var repository = new RecordingPortfolioRepository(portfolio);
        var broadcaster = new RecordingPortfolioSummaryBroadcaster();
        var handler = CreateHandler(repository, new IncompleteBitcoinBlockchainService(), broadcaster);

        await handler.HandleAsync(new BitcoinWalletConnected(_portfolioId, _walletId));

        Assert.Same(portfolio, repository.Stored);
        Assert.Equal(BitcoinWalletSyncStatus.Synced, Assert.Single(portfolio.BitcoinWallets).SyncStatus);
        Assert.Empty(broadcaster.PushedPortfolioIds);
        Assert.Empty(broadcaster.PushedChartUpdatedPortfolioIds);
        Assert.Equal([_portfolioId, _portfolioId], broadcaster.PushedWalletsUpdatedPortfolioIds);
    }

    [Fact]
    public async Task HandleAsync_WhenPortfolioIsMissing_DoesNotStoreOrThrow()
    {
        var repository = new RecordingPortfolioRepository(portfolio: null);
        var broadcaster = new RecordingPortfolioSummaryBroadcaster();
        var handler = CreateHandler(repository, new StubBlockchainService(0m), broadcaster);

        await handler.HandleAsync(new BitcoinWalletConnected(_portfolioId, _walletId));

        Assert.Null(repository.Stored);
        Assert.Empty(broadcaster.PushedPortfolioIds);
        Assert.Empty(broadcaster.PushedWalletsUpdatedPortfolioIds);
    }

    [Fact]
    public async Task HandleAsync_WhenWalletWasDisconnected_DoesNotStoreOrThrow()
    {
        var portfolio = new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            new UserId(Guid.NewGuid())
        );
        var repository = new RecordingPortfolioRepository(portfolio);
        var broadcaster = new RecordingPortfolioSummaryBroadcaster();
        var handler = CreateHandler(repository, new StubBlockchainService(0m), broadcaster);

        await handler.HandleAsync(new BitcoinWalletConnected(_portfolioId, _walletId));

        Assert.Null(repository.Stored);
        Assert.Empty(broadcaster.PushedPortfolioIds);
        Assert.Empty(broadcaster.PushedWalletsUpdatedPortfolioIds);
    }

    private BitcoinWalletConnectedEventHandler CreateHandler(
        IPortfolioRepository repository,
        IBitcoinBlockchainService blockchain,
        IPortfolioSummaryBroadcaster broadcaster
    ) =>
        new(
            new BitcoinWalletSyncRunner(
                repository,
                new NoOpTransactionService(),
                blockchain,
                new StubHistoricalBitcoinPriceProvider(),
                broadcaster,
                NullLogger<BitcoinWalletSyncRunner>.Instance
            ),
            NullLogger<BitcoinWalletConnectedEventHandler>.Instance
        );

    private Portfolio CreatePortfolio(bool treatTransactionsAsInvestments = false)
    {
        var wallet = new BitcoinWallet(
            _walletId,
            _portfolioId,
            BitcoinAddresses.From([Address]),
            new WalletName("Wallet"),
            BlockchainNetwork.BitcoinMainnet,
            DateTimeOffset.UtcNow,
            BitcoinAmount.Zero,
            [],
            treatTransactionsAsInvestments: treatTransactionsAsInvestments
        );

        return new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            new UserId(Guid.NewGuid()),
            displayCurrency: FiatCurrency.UsDollar,
            bitcoinWallets: new BitcoinWallets([wallet])
        );
    }

    private static BlockchainTransaction CreateTransaction(
        BitcoinWalletId walletId,
        PortfolioId portfolioId,
        TransactionType type,
        decimal amount
    ) =>
        new(
            TransactionHash: new TransactionHash(Guid.NewGuid().ToString("N")),
            Status: BlockchainTransactionStatus.Confirmed,
            FromAddress: new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa"),
            ToAddress: new BitcoinAddress(Address),
            FiatFee: FiatAmount.ZeroUsDollars,
            BitcoinWalletId: walletId,
            PortfolioId: new PortfolioId(Guid.NewGuid()),
            TransactionId: new TransactionId(Guid.NewGuid()),
            Type: type,
            FiatAmountInUsd: new FiatAmount(50_000m, FiatCurrency.UsDollar),
            BtcAmount: new BitcoinAmount(amount),
            Timestamp: new DateTimeOffset(2025, 1, 1, 12, 0, 0, TimeSpan.Zero),
            MarketPriceInUsd: new FiatAmount(50_000m, FiatCurrency.UsDollar),
            TransactionSource: TransactionSource.FromWallet(walletId, "Wallet"),
            FiatAmountInDisplayCurrency: new FiatAmount(50_000m, FiatCurrency.UsDollar)
        );

    private sealed class StubBlockchainService(
        decimal balance,
        params BlockchainTransaction[] transactions
    ) : IBitcoinBlockchainService
    {
        public Task<BitcoinWalletHistory> GetTransactionsAsync(
            IBitcoinWallet wallet,
            CancellationToken cancellationToken = default
        ) =>
            Task.FromResult(
                new BitcoinWalletHistory(transactions, true, transactions.Length)
            );

        public Task<BitcoinAddresses> DiscoverAddressesAsync(
            WatchOnlyDescriptor descriptor,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(BitcoinAddresses.From([descriptor.PrimaryAddress]));

        public Task<BitcoinAmount> GetCurrentBalanceAsync(
            BitcoinAddresses walletAddresses,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(new BitcoinAmount(balance));
    }

    private sealed class IncompleteBitcoinBlockchainService : IBitcoinBlockchainService
    {
        public Task<BitcoinWalletHistory> GetTransactionsAsync(
            IBitcoinWallet wallet,
            CancellationToken cancellationToken = default
        ) =>
            Task.FromResult(
                new BitcoinWalletHistory([], false, 67_504)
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

    private sealed class StubHistoricalBitcoinPriceProvider : IHistoricalBitcoinPriceProvider
    {
        public Task<IBitcoinPrice> GetHistoricalPriceOnDateAsync(
            FiatCurrency fiatCurrency,
            DateOnly date,
            CancellationToken cancellationToken = default
        ) => Task.FromResult<IBitcoinPrice>(new StubPrice(date, fiatCurrency));

        public Task<Dictionary<DateOnly, IBitcoinPrice>> GetHistoricalPriceOfDateIntervalAsync(
            FiatCurrency fiatCurrency,
            DateOnly startDate,
            DateOnly endDate,
            CancellationToken cancellationToken = default
        ) =>
            Task.FromResult(
                Enumerable
                    .Range(0, endDate.DayNumber - startDate.DayNumber + 1)
                    .Select(offset => startDate.AddDays(offset))
                    .ToDictionary(date => date, date => (IBitcoinPrice)new StubPrice(date, fiatCurrency))
            );

        private sealed record StubPrice(DateOnly Date, FiatCurrency Currency) : IBitcoinPrice
        {
            public FiatAmount Price => new(50_000m, Currency);
            public FiatAmount? Open => null;
            public FiatAmount? High => null;
            public FiatAmount? Low => null;
            public FiatAmount Close => new(50_000m, Currency);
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

    private sealed class RecordingPortfolioRepository(IPortfolio? portfolio) : IPortfolioRepository
    {
        public IPortfolio? Stored { get; private set; }

        public Task<IPortfolio?> FindByAsync(
            UserId userId,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(portfolio);

        public Task<IPortfolio?> FindByAsync(
            PortfolioId portfolioId,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(portfolio);

        public Task StoreAsync(IPortfolio aggregateRoot, CancellationToken cancellationToken)
        {
            Stored = aggregateRoot;
            return Task.CompletedTask;
        }
    }

    private sealed class NoOpTransactionService : ITransactionService
    {
        public Task<ITransactionScope> BeginTransactionAsync(
            CancellationToken cancellationToken = default
        ) => Task.FromResult<ITransactionScope>(new Scope());

        private sealed class Scope : ITransactionScope
        {
            public Task CommitAsync(CancellationToken cancellationToken) => Task.CompletedTask;

            public Task RollbackAsync(CancellationToken cancellationToken) => Task.CompletedTask;

            public ValueTask DisposeAsync() => ValueTask.CompletedTask;
        }
    }

    private sealed class RecordingPortfolioSummaryBroadcaster : IPortfolioSummaryBroadcaster
    {
        public List<PortfolioId> PushedPortfolioIds { get; } = [];

        public List<PortfolioId> PushedWalletsUpdatedPortfolioIds { get; } = [];

        public List<PortfolioId> PushedChartUpdatedPortfolioIds { get; } = [];

        public Task BroadcastToAllConnectionsAsync(CancellationToken cancellationToken = default) =>
            Task.CompletedTask;

        public Task PushPortfolioSummaryAsync(
            PortfolioId portfolioId,
            CancellationToken cancellationToken = default
        )
        {
            PushedPortfolioIds.Add(portfolioId);
            return Task.CompletedTask;
        }

        public Task PushWalletsUpdatedAsync(
            PortfolioId portfolioId,
            CancellationToken cancellationToken = default
        )
        {
            PushedWalletsUpdatedPortfolioIds.Add(portfolioId);
            return Task.CompletedTask;
        }

        public Task PushPortfolioChartUpdatedAsync(
            PortfolioId portfolioId,
            CancellationToken cancellationToken = default
        )
        {
            PushedChartUpdatedPortfolioIds.Add(portfolioId);
            return Task.CompletedTask;
        }
    }
}
