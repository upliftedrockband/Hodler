using Hodler.Application.Portfolios.Services;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Ports.Repositories;
using System.Net;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Portfolios;

public class BitcoinWalletSyncRunnerTests
{
    private const string Address = "1BoatSLRHtKNngkdXEeobR76b53LETtpyT";
    private const string OtherAddress = "1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa";

    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly BitcoinWalletId _walletId = new(Guid.NewGuid());
    private readonly UserId _userId = new(Guid.NewGuid());

    [Fact]
    public async Task RunAsync_ReloadsBeforeApplyingSoATradeAddedDuringTheImportSurvives()
    {
        var snapshot = CreatePortfolio();
        var fresh = CreatePortfolio();
        AddWallet(fresh, "Added while importing");
        var repository = new SwappingRepository(snapshot, fresh);
        var broadcaster = new RecordingBroadcaster();
        var runner = CreateRunner(repository, new StubBlockchainService(), broadcaster);

        await runner.RunAsync(_portfolioId, _walletId);

        Assert.Same(fresh, repository.Stored);
        Assert.Equal(2, repository.FindCalls);
        Assert.Equal(2, fresh.BitcoinWallets.Count);
        var synced = fresh.BitcoinWallets.FindById(_walletId)!;
        Assert.Equal(BitcoinWalletSyncStatus.Synced, synced.SyncStatus);
        Assert.Single(synced.Transactions);
        Assert.Empty(broadcaster.SummaryUpdated);
        Assert.Empty(broadcaster.ChartUpdated);
    }

    [Fact]
    public async Task RunAsync_WithInvestmentWallet_PushesSummaryAndChartAfterSuccess()
    {
        var portfolio = CreatePortfolio(treatTransactionsAsInvestments: true);
        var repository = new SwappingRepository(portfolio);
        var broadcaster = new RecordingBroadcaster();
        var runner = CreateRunner(repository, new StubBlockchainService(), broadcaster);

        await runner.RunAsync(_portfolioId, _walletId);

        Assert.Equal([_portfolioId], broadcaster.SummaryUpdated);
        Assert.Equal([_portfolioId], broadcaster.ChartUpdated);
        Assert.Equal([_portfolioId, _portfolioId], broadcaster.WalletsUpdated);
    }

    [Fact]
    public async Task RunAsync_OnConcurrencyConflictReloadsReappliesAndRetries()
    {
        var snapshot = CreatePortfolio();
        var stale = CreatePortfolio();
        var fresh = CreatePortfolio();
        AddWallet(fresh, "Concurrent wallet");
        var repository = new SwappingRepository(snapshot, stale, fresh)
        {
            FailStoresWithConflict = 1,
        };
        var broadcaster = new RecordingBroadcaster();
        var runner = CreateRunner(repository, new StubBlockchainService(), broadcaster);

        await runner.RunAsync(_portfolioId, _walletId);

        Assert.Equal(2, repository.StoreAttempts);
        Assert.Same(fresh, repository.Stored);
        Assert.Equal(2, fresh.BitcoinWallets.Count);
        Assert.Equal(BitcoinWalletSyncStatus.Synced, fresh.BitcoinWallets.FindById(_walletId)!.SyncStatus);
    }

    [Fact]
    public async Task RunAsync_WhenProviderFailsMarksTheWalletFailedAndRethrows()
    {
        var portfolio = CreatePortfolio();
        var repository = new SwappingRepository(portfolio);
        var broadcaster = new RecordingBroadcaster();
        var runner = CreateRunner(repository, new ThrowingBlockchainService(), broadcaster);

        await Assert.ThrowsAsync<HttpRequestException>(
            () => runner.RunAsync(_portfolioId, _walletId)
        );

        var wallet = Assert.Single(portfolio.BitcoinWallets);
        Assert.Equal(BitcoinWalletSyncStatus.Failed, wallet.SyncStatus);
        Assert.Equal(BitcoinWalletSyncFailureCodes.ProviderError, wallet.LastSyncFailureCode);
        Assert.Null(wallet.LastSynced);
        Assert.Null(wallet.SyncRequestedAt);
        Assert.Empty(wallet.Transactions);
        // Start-of-import push plus the failure push.
        Assert.Equal([_portfolioId, _portfolioId], broadcaster.WalletsUpdated);
    }

    [Fact]
    public async Task RunAsync_WhenStoringTheImportFails_MarksFailedAndClearsPending()
    {
        var portfolio = CreatePortfolio();
        var repository = new FailingStoreRepository(portfolio);
        var broadcaster = new RecordingBroadcaster();
        var runner = CreateRunner(repository, new StubBlockchainService(), broadcaster);

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => runner.RunAsync(_portfolioId, _walletId)
        );

        var wallet = Assert.Single(portfolio.BitcoinWallets);
        Assert.Equal(BitcoinWalletSyncStatus.Failed, wallet.SyncStatus);
        Assert.Equal(BitcoinWalletSyncFailureCodes.ProviderError, wallet.LastSyncFailureCode);
        Assert.Null(wallet.SyncRequestedAt);
        Assert.Equal([_portfolioId, _portfolioId], broadcaster.WalletsUpdated);
    }

    [Fact]
    public async Task RunAsync_WhenProviderRejectsTheAddress_RecordsInvalidAddress()
    {
        var portfolio = CreatePortfolio();
        var repository = new SwappingRepository(portfolio);
        var broadcaster = new RecordingBroadcaster();
        var runner = CreateRunner(
            repository,
            new BadRequestBlockchainService(),
            broadcaster
        );

        await Assert.ThrowsAsync<HttpRequestException>(
            () => runner.RunAsync(_portfolioId, _walletId)
        );

        var wallet = Assert.Single(portfolio.BitcoinWallets);
        Assert.Equal(BitcoinWalletSyncStatus.Failed, wallet.SyncStatus);
        Assert.Equal(BitcoinWalletSyncFailureCodes.InvalidAddress, wallet.LastSyncFailureCode);
    }

    private BitcoinWalletSyncRunner CreateRunner(
        IPortfolioRepository repository,
        IBitcoinBlockchainService blockchain,
        RecordingBroadcaster broadcaster
    ) =>
        new(
            repository,
            new NoOpTransactionService(),
            blockchain,
            new StubPriceProvider(),
            broadcaster,
            NullLogger<BitcoinWalletSyncRunner>.Instance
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
            treatTransactionsAsInvestments: treatTransactionsAsInvestments,
            syncRequestedAt: DateTimeOffset.UtcNow
        );

        return new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            _userId,
            displayCurrency: FiatCurrency.UsDollar,
            bitcoinWallets: new BitcoinWallets([wallet])
        );
    }

    private static void AddWallet(Portfolio portfolio, string name)
    {
        // The extra wallet is created through the aggregate so the snapshot mirrors what a
        // concurrent request would have persisted while the import was running.
        var result = portfolio.ConnectBitcoinWallet(
            BitcoinAddresses.From([OtherAddress]),
            new WalletName(name)
        );
        Assert.True(result.IsSuccess);
    }

    private static BlockchainTransaction CreateTransaction(
        BitcoinWalletId walletId,
        PortfolioId portfolioId
    ) =>
        new(
            TransactionHash: new TransactionHash(Guid.NewGuid().ToString("N")),
            Status: BlockchainTransactionStatus.Confirmed,
            FromAddress: new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa"),
            ToAddress: new BitcoinAddress(Address),
            FiatFee: FiatAmount.ZeroUsDollars,
            BitcoinWalletId: walletId,
            PortfolioId: portfolioId,
            TransactionId: new TransactionId(Guid.NewGuid()),
            Type: TransactionType.Received,
            FiatAmountInUsd: new FiatAmount(50_000m, FiatCurrency.UsDollar),
            BtcAmount: new BitcoinAmount(1m),
            Timestamp: new DateTimeOffset(2025, 1, 1, 12, 0, 0, TimeSpan.Zero),
            MarketPriceInUsd: new FiatAmount(50_000m, FiatCurrency.UsDollar),
            TransactionSource: TransactionSource.FromWallet(walletId, "Wallet"),
            FiatAmountInDisplayCurrency: new FiatAmount(50_000m, FiatCurrency.UsDollar)
        );

    private sealed class StubBlockchainService : IBitcoinBlockchainService
    {
        public Task<BitcoinWalletHistory> GetTransactionsAsync(
            IBitcoinWallet wallet,
            CancellationToken cancellationToken = default
        ) =>
            Task.FromResult(
                new BitcoinWalletHistory(
                    [CreateTransaction(wallet.Id, wallet.PortfolioId)],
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
        ) => Task.FromResult(new BitcoinAmount(1m));
    }

    private sealed class ThrowingBlockchainService : IBitcoinBlockchainService
    {
        public Task<BitcoinWalletHistory> GetTransactionsAsync(
            IBitcoinWallet wallet,
            CancellationToken cancellationToken = default
        ) => throw new HttpRequestException("provider unreachable");

        public Task<BitcoinAddresses> DiscoverAddressesAsync(
            WatchOnlyDescriptor descriptor,
            CancellationToken cancellationToken = default
        ) => throw new HttpRequestException("provider unreachable");

        public Task<BitcoinAmount> GetCurrentBalanceAsync(
            BitcoinAddresses walletAddresses,
            CancellationToken cancellationToken = default
        ) => throw new HttpRequestException("provider unreachable");
    }

    private sealed class BadRequestBlockchainService : IBitcoinBlockchainService
    {
        public Task<BitcoinWalletHistory> GetTransactionsAsync(
            IBitcoinWallet wallet,
            CancellationToken cancellationToken = default
        ) => throw new HttpRequestException("bad request", null, HttpStatusCode.BadRequest);

        public Task<BitcoinAddresses> DiscoverAddressesAsync(
            WatchOnlyDescriptor descriptor,
            CancellationToken cancellationToken = default
        ) => throw new HttpRequestException("bad request", null, HttpStatusCode.BadRequest);

        public Task<BitcoinAmount> GetCurrentBalanceAsync(
            BitcoinAddresses walletAddresses,
            CancellationToken cancellationToken = default
        ) => throw new HttpRequestException("bad request", null, HttpStatusCode.BadRequest);
    }

    private sealed class SwappingRepository(params IPortfolio[] portfolios) : IPortfolioRepository
    {
        private int _findIndex;

        public IPortfolio? Stored { get; private set; }
        public int FindCalls { get; private set; }
        public int StoreAttempts { get; private set; }
        public int FailStoresWithConflict { get; set; }

        public Task<IPortfolio?> FindByAsync(
            UserId userId,
            CancellationToken cancellationToken = default
        ) => FindAsync();

        public Task<IPortfolio?> FindByAsync(
            PortfolioId portfolioId,
            CancellationToken cancellationToken = default
        ) => FindAsync();

        private Task<IPortfolio?> FindAsync()
        {
            FindCalls++;
            var index = Math.Min(_findIndex, portfolios.Length - 1);
            var result = portfolios[index];
            _findIndex++;
            return Task.FromResult<IPortfolio?>(result);
        }

        public Task StoreAsync(IPortfolio aggregateRoot, CancellationToken cancellationToken)
        {
            StoreAttempts++;
            if (StoreAttempts <= FailStoresWithConflict)
                throw new ConcurrencyConflictException();

            Stored = aggregateRoot;
            return Task.CompletedTask;
        }
    }

    private sealed class FailingStoreRepository(IPortfolio portfolio) : IPortfolioRepository
    {
        private int _storeCalls;

        public Task<IPortfolio?> FindByAsync(
            UserId userId,
            CancellationToken cancellationToken = default
        ) => Task.FromResult<IPortfolio?>(portfolio);

        public Task<IPortfolio?> FindByAsync(
            PortfolioId portfolioId,
            CancellationToken cancellationToken = default
        ) => Task.FromResult<IPortfolio?>(portfolio);

        public Task StoreAsync(IPortfolio aggregateRoot, CancellationToken cancellationToken)
        {
            _storeCalls++;
            return _storeCalls == 1
                ? throw new InvalidOperationException("storage failure")
                : Task.CompletedTask;
        }
    }

    private sealed class RecordingBroadcaster : IPortfolioSummaryBroadcaster
    {
        public List<PortfolioId> WalletsUpdated { get; } = [];
        public List<PortfolioId> SummaryUpdated { get; } = [];
        public List<PortfolioId> ChartUpdated { get; } = [];

        public Task BroadcastToAllConnectionsAsync(CancellationToken cancellationToken = default) =>
            Task.CompletedTask;

        public Task PushPortfolioSummaryAsync(
            PortfolioId portfolioId,
            CancellationToken cancellationToken = default
        )
        {
            SummaryUpdated.Add(portfolioId);
            return Task.CompletedTask;
        }

        public Task PushWalletsUpdatedAsync(
            PortfolioId portfolioId,
            CancellationToken cancellationToken = default
        )
        {
            WalletsUpdated.Add(portfolioId);
            return Task.CompletedTask;
        }

        public Task PushPortfolioChartUpdatedAsync(
            PortfolioId portfolioId,
            CancellationToken cancellationToken = default
        )
        {
            ChartUpdated.Add(portfolioId);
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

    private sealed class StubPriceProvider : IHistoricalBitcoinPriceProvider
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

            public void OnBeforeStore() { }

            public void OnAfterStore() { }

            public DomainEventQueue DomainEventQueue { get; } = new();
        }
    }
}
