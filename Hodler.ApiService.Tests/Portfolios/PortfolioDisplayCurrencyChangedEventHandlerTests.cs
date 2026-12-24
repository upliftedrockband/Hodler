using Hodler.Application.Portfolios.EventHandler;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Events;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Portfolios;

public class PortfolioDisplayCurrencyChangedEventHandlerTests
{
    private static readonly DateTimeOffset ReceivedAt = new(2025, 1, 1, 12, 0, 0, TimeSpan.Zero);
    private static readonly DateTimeOffset SentAt = new(2025, 1, 2, 12, 0, 0, TimeSpan.Zero);
    private const decimal EuroPrice = 60_000m;

    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly UserId _userId = new(Guid.NewGuid());
    private readonly BitcoinWalletId _walletId = new(Guid.NewGuid());

    [Fact]
    public async Task HandleAsync_UpdatesBlockchainTransactionDisplayAmountsToNewCurrency()
    {
        // Arrange
        var portfolio = CreatePortfolio(FiatCurrency.Euro, includeWalletTransactions: true);
        var (handler, repository, broadcaster) = CreateHandler(portfolio);

        // Act
        await handler.HandleAsync(new PortfolioDisplayCurrencyChanged(_portfolioId, FiatCurrency.Euro));

        // Assert
        Assert.NotNull(repository.Stored);
        AssertTargetedPush(broadcaster);
        var wallet = Assert.Single(repository.Stored!.BitcoinWallets);
        var transactions = wallet.Transactions.OrderBy(t => t.Timestamp).ToList();

        Assert.Equal(FiatCurrency.Euro.Id, transactions[0].FiatAmountInDisplayCurrency.FiatCurrency.Id);
        Assert.Equal(0.5m * EuroPrice, transactions[0].FiatAmountInDisplayCurrency.Amount);
        Assert.Equal(FiatCurrency.Euro.Id, transactions[1].FiatAmountInDisplayCurrency.FiatCurrency.Id);
        Assert.Equal(0.2m * EuroPrice, transactions[1].FiatAmountInDisplayCurrency.Amount);

        // USD values keep the original on-chain price.
        Assert.Equal(25_000m, transactions[0].FiatAmountInUsd.Amount);
        Assert.Equal(FiatCurrency.UsDollar.Id, transactions[0].FiatAmountInUsd.FiatCurrency.Id);
    }

    [Fact]
    public async Task HandleAsync_UpdatesManualAndBlockchainTransactionsTogether()
    {
        // Arrange
        var manualTransaction = new Transaction(
            _portfolioId,
            new TransactionId(Guid.NewGuid()),
            TransactionType.Buy,
            new FiatAmount(10_000m, FiatCurrency.UsDollar),
            new BitcoinAmount(0.25m),
            ReceivedAt.AddDays(-3),
            new FiatAmount(40_000m, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(10_000m, FiatCurrency.UsDollar)
        );

        var portfolio = CreatePortfolio(FiatCurrency.Euro, [manualTransaction]);
        var (handler, repository, broadcaster) = CreateHandler(portfolio);

        // Act
        await handler.HandleAsync(new PortfolioDisplayCurrencyChanged(_portfolioId, FiatCurrency.Euro));

        // Assert
        Assert.NotNull(repository.Stored);
        AssertTargetedPush(broadcaster);

        var storedManual = Assert.Single(repository.Stored!.ManualTransactions);
        Assert.Equal(FiatCurrency.Euro.Id, storedManual.FiatAmountInDisplayCurrency.FiatCurrency.Id);
        Assert.Equal(0.25m * EuroPrice, storedManual.FiatAmountInDisplayCurrency.Amount);

        var storedWallet = Assert.Single(repository.Stored.BitcoinWallets);
        Assert.All(
            storedWallet.Transactions,
            transaction => Assert.Equal(
                FiatCurrency.Euro.Id,
                transaction.FiatAmountInDisplayCurrency.FiatCurrency.Id
            )
        );
    }

    [Fact]
    public async Task HandleAsync_WithNoTransactions_DoesNotStoreAnything()
    {
        // Arrange
        var portfolio = CreatePortfolio(FiatCurrency.Euro, includeWalletTransactions: false);
        var (handler, repository, broadcaster) = CreateHandler(portfolio);

        // Act
        await handler.HandleAsync(new PortfolioDisplayCurrencyChanged(_portfolioId, FiatCurrency.Euro));

        // Assert
        Assert.Null(repository.Stored);
        Assert.Empty(broadcaster.PushedPortfolioIds);
        Assert.Empty(broadcaster.PushedWalletsUpdatedPortfolioIds);
        Assert.Equal(0, broadcaster.BroadcastCount);
    }

    [Fact]
    public async Task HandleAsync_WhenPortfolioIsMissing_DoesNotThrow()
    {
        // Arrange
        var repository = new RecordingPortfolioRepository(portfolio: null);
        var handler = new PortfolioDisplayCurrencyChangedEventHandler(
            repository,
            CreatePriceProvider().Object,
            new RecordingPortfolioSummaryBroadcaster(),
            NullLogger<PortfolioDisplayCurrencyChangedEventHandler>.Instance
        );

        // Act
        await handler.HandleAsync(new PortfolioDisplayCurrencyChanged(_portfolioId, FiatCurrency.Euro));

        // Assert
        Assert.Null(repository.Stored);
    }

    /// <summary>
    /// The handler must target the changed portfolio only; broadcasting to every connection would
    /// notify clients tracking unrelated portfolios.
    /// </summary>
    private void AssertTargetedPush(RecordingPortfolioSummaryBroadcaster broadcaster)
    {
        Assert.Equal([_portfolioId], broadcaster.PushedPortfolioIds);
        Assert.Equal([_portfolioId], broadcaster.PushedWalletsUpdatedPortfolioIds);
        Assert.Equal(0, broadcaster.BroadcastCount);
    }

    private (
        PortfolioDisplayCurrencyChangedEventHandler Handler,
        RecordingPortfolioRepository Repository,
        RecordingPortfolioSummaryBroadcaster Broadcaster
    ) CreateHandler(IPortfolio portfolio)
    {
        var repository = new RecordingPortfolioRepository(portfolio);
        var broadcaster = new RecordingPortfolioSummaryBroadcaster();

        var handler = new PortfolioDisplayCurrencyChangedEventHandler(
            repository,
            CreatePriceProvider().Object,
            broadcaster,
            NullLogger<PortfolioDisplayCurrencyChangedEventHandler>.Instance
        );

        return (handler, repository, broadcaster);
    }

    private static Mock<IHistoricalBitcoinPriceProvider> CreatePriceProvider()
    {
        var priceProvider = new Mock<IHistoricalBitcoinPriceProvider>();
        priceProvider
            .Setup(x => x.GetHistoricalPriceOfDateIntervalAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync((FiatCurrency currency, DateOnly start, DateOnly end, CancellationToken _) =>
            {
                var result = new Dictionary<DateOnly, IBitcoinPrice>();
                for (var date = start; date <= end; date = date.AddDays(1))
                {
                    result[date] = new StubBitcoinPrice(date, currency, EuroPrice);
                }

                return result;
            });

        priceProvider
            .Setup(x => x.GetHistoricalPriceOnDateAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync((FiatCurrency currency, DateOnly date, CancellationToken _) =>
                (IBitcoinPrice)new StubBitcoinPrice(date, currency, EuroPrice));

        return priceProvider;
    }

    private IPortfolio CreatePortfolio(
        FiatCurrency displayCurrency,
        IReadOnlyCollection<Transaction>? manualTransactions = null,
        bool includeWalletTransactions = true
    )
    {
        var walletTransactions = includeWalletTransactions
            ? new List<BlockchainTransaction>
            {
                CreateBlockchainTransaction(TransactionType.Received, 0.5m, 25_000m, ReceivedAt),
                CreateBlockchainTransaction(TransactionType.Sent, 0.2m, 12_000m, SentAt)
            }
            : [];

        var wallet = new BitcoinWallet(
            _walletId,
            _portfolioId,
            new BitcoinAddresses([new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa")]),
            new WalletName("Wallet"),
            BlockchainNetwork.BitcoinMainnet,
            ReceivedAt,
            new BitcoinAmount(0.3m),
            walletTransactions,
            treatTransactionsAsInvestments: true
        );

        return new Portfolio(
            _portfolioId,
            new ManualTransactions(manualTransactions ?? []),
            _userId,
            displayCurrency,
            new BitcoinWallets([wallet])
        );
    }

    private BlockchainTransaction CreateBlockchainTransaction(
        TransactionType type,
        decimal btcAmount,
        decimal fiatValue,
        DateTimeOffset timestamp
    ) =>
        new(
            TransactionHash: new TransactionHash(Guid.NewGuid().ToString("N")),
            Status: BlockchainTransactionStatus.Confirmed,
            FromAddress: new BitcoinAddress("1BoatSLRHtKNngkdXEeobR76b53LETtpyT"),
            ToAddress: new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa"),
            FiatFee: FiatAmount.ZeroUsDollars,
            BitcoinWalletId: _walletId,
            PortfolioId: _portfolioId,
            TransactionId: new TransactionId(Guid.NewGuid()),
            Type: type,
            FiatAmountInUsd: new FiatAmount(fiatValue, FiatCurrency.UsDollar),
            BtcAmount: new BitcoinAmount(btcAmount),
            Timestamp: timestamp,
            MarketPriceInUsd: new FiatAmount(fiatValue / btcAmount, FiatCurrency.UsDollar),
            TransactionSource: TransactionSource.FromWallet(_walletId, "Wallet"),
            FiatAmountInDisplayCurrency: new FiatAmount(fiatValue, FiatCurrency.UsDollar),
            TransactionFee: BitcoinAmount.Zero,
            Note: null
        );

    private sealed class RecordingPortfolioSummaryBroadcaster : IPortfolioSummaryBroadcaster
    {
        public List<PortfolioId> PushedPortfolioIds { get; } = [];

        public List<PortfolioId> PushedWalletsUpdatedPortfolioIds { get; } = [];

        public int BroadcastCount { get; private set; }

        public Task BroadcastToAllConnectionsAsync(CancellationToken cancellationToken = default)
        {
            BroadcastCount++;
            return Task.CompletedTask;
        }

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
        ) => Task.CompletedTask;
    }

    private sealed class RecordingPortfolioRepository(IPortfolio? portfolio) : IPortfolioRepository
    {
        public IPortfolio? Stored { get; private set; }

        public Task<IPortfolio?> FindByAsync(UserId userId, CancellationToken cancellationToken = default) =>
            Task.FromResult(portfolio);

        public Task<IPortfolio?> FindByAsync(PortfolioId portfolioId, CancellationToken cancellationToken = default) =>
            Task.FromResult(portfolio);

        public Task StoreAsync(IPortfolio aggregateRoot, CancellationToken cancellationToken)
        {
            Stored = aggregateRoot;
            return Task.CompletedTask;
        }
    }

    private sealed record StubBitcoinPrice(
        DateOnly Date,
        FiatCurrency Currency,
        decimal PriceAmount
    ) : IBitcoinPrice
    {
        public FiatAmount Price => new(PriceAmount, Currency);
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
