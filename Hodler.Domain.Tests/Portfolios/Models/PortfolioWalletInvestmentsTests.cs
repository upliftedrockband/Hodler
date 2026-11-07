using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Microsoft.Extensions.Internal;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class PortfolioWalletInvestmentsTests
{
    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly UserId _userId = new(Guid.NewGuid());
    private readonly BitcoinWalletId _walletId = new(Guid.NewGuid());
    private readonly DateTimeOffset _receivedAt = new(2025, 1, 1, 12, 0, 0, TimeSpan.Zero);
    private readonly DateTimeOffset _sentAt = new(2025, 1, 2, 12, 0, 0, TimeSpan.Zero);

    [Fact]
    public void GetSummaryReport_WhenWalletTreatsTransactionsAsInvestments_AddsReceivedAsBuyAndSentAsSell()
    {
        // Arrange
        var portfolio = CreatePortfolio(treatTransactionsAsInvestments: true);

        // Act
        var summary = portfolio.GetSummaryReport(new FiatAmount(50_000m, FiatCurrency.UsDollar));

        // Assert
        Assert.Equal(0.3m, summary.TotalBitcoin.Amount);
        Assert.Equal(13_000m, summary.FiatNetInvested.Amount);
        Assert.Equal(15_000m, summary.PortfolioValue.Amount);
        Assert.Equal(2_000m, summary.FiatReturnOnInvestment.Amount);
    }

    [Fact]
    public void GetSummaryReport_WhenWalletDoesNotTreatTransactionsAsInvestments_IgnoresWalletTransactions()
    {
        // Arrange
        var portfolio = CreatePortfolio(treatTransactionsAsInvestments: false);

        // Act
        var summary = portfolio.GetSummaryReport(new FiatAmount(50_000m, FiatCurrency.UsDollar));

        // Assert
        Assert.Equal(0m, summary.TotalBitcoin.Amount);
        Assert.Equal(0m, summary.FiatNetInvested.Amount);
        Assert.Equal(0m, summary.PortfolioValue.Amount);
    }

    [Fact]
    public void GetSummaryReport_WhenWalletTreatsTransactionsAsInvestments_KeepsManualTransactions()
    {
        // Arrange
        var manualTransaction = CreateTransaction(
            TransactionType.Buy,
            fiatAmount: 20_000m,
            btcAmount: 0.4m,
            timestamp: _receivedAt.AddDays(-1)
        );
        var portfolio = CreatePortfolio(
            treatTransactionsAsInvestments: true,
            manualTransactions: [manualTransaction]
        );

        // Act
        var summary = portfolio.GetSummaryReport(new FiatAmount(50_000m, FiatCurrency.UsDollar));

        // Assert
        // Manual buy of 0.4 BTC plus wallet received 0.5 BTC minus sent 0.2 BTC.
        Assert.Equal(0.7m, summary.TotalBitcoin.Amount);
        Assert.Equal(33_000m, summary.FiatNetInvested.Amount);
    }

    [Fact]
    public void GetSummaryReport_WhenSyncedHistoryIsPartial_UsesWalletBalanceAsHoldings()
    {
        // Arrange: a long-lived address whose stored transactions are only the latest page, so the
        // known flows (0.0001 BTC) are far below the real balance (57.70717294 BTC).
        var wallet = CreateWallet(
            treatTransactionsAsInvestments: true,
            balance: 57.70717294m,
            transactions:
            [
                CreateBlockchainTransaction(
                    TransactionType.Received,
                    0.0001m,
                    fiatValue: 6.8m,
                    marketPrice: 68_000m,
                    timestamp: _receivedAt
                )
            ]
        );
        var portfolio = new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            _userId,
            displayCurrency: FiatCurrency.UsDollar,
            bitcoinWallets: new BitcoinWallets([wallet])
        );

        // Act
        var summary = portfolio.GetSummaryReport(new FiatAmount(67_910.92m, FiatCurrency.UsDollar));

        // Assert
        Assert.Equal(57.70717294m, summary.TotalBitcoin.Amount);
        Assert.Equal(57.70717294m * 67_910.92m, summary.PortfolioValue.Amount, 2);
    }

    [Fact]
    public void GetSummaryReport_WhenWalletHasNoSyncedTransactions_StillCountsTheBalance()
    {
        // Arrange
        var wallet = CreateWallet(
            treatTransactionsAsInvestments: true,
            balance: 2m,
            transactions: []
        );
        var portfolio = new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            _userId,
            displayCurrency: FiatCurrency.UsDollar,
            bitcoinWallets: new BitcoinWallets([wallet])
        );

        // Act
        var summary = portfolio.GetSummaryReport(new FiatAmount(50_000m, FiatCurrency.UsDollar));

        // Assert
        Assert.Equal(2m, summary.TotalBitcoin.Amount);
        Assert.Equal(100_000m, summary.PortfolioValue.Amount);
    }

    [Fact]
    public async Task CalculatePortfolioValueChartAsync_WhenSyncedHistoryIsPartial_EndsAtTheWalletBalance()
    {
        // Arrange
        var wallet = CreateWallet(
            treatTransactionsAsInvestments: true,
            balance: 10m,
            transactions:
            [
                CreateBlockchainTransaction(
                    TransactionType.Received,
                    0.0001m,
                    fiatValue: 6.8m,
                    marketPrice: 68_000m,
                    timestamp: _receivedAt
                )
            ]
        );
        var portfolio = new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            _userId,
            displayCurrency: FiatCurrency.UsDollar,
            bitcoinWallets: new BitcoinWallets([wallet])
        );
        var priceProvider = new StubHistoricalBitcoinPriceProvider(50_000m);
        var systemClock = new StubSystemClock(_sentAt.AddDays(5));

        // Act
        var spots = (await portfolio.CalculatePortfolioValueChartAsync(priceProvider, systemClock))
            .OrderBy(x => x.Date)
            .ToList();

        // Assert: the last spot reflects the real holding, not the truncated flow sum.
        Assert.Equal(10m * 50_000m, spots[^1].PortfolioValue.Amount);
    }

    [Fact]
    public async Task CalculatePortfolioValueChartAsync_WhenWalletHistoryStartsToday_StillReturnsALine()
    {
        // Arrange: a wallet connected and synced today, so every transaction is dated today.
        var today = new DateTimeOffset(2025, 1, 2, 12, 0, 0, TimeSpan.Zero);
        var wallet = CreateWallet(
            treatTransactionsAsInvestments: true,
            balance: 1m,
            transactions:
            [
                CreateBlockchainTransaction(
                    TransactionType.Received,
                    1m,
                    fiatValue: 50_000m,
                    marketPrice: 50_000m,
                    timestamp: today
                )
            ]
        );
        var portfolio = new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            _userId,
            displayCurrency: FiatCurrency.UsDollar,
            bitcoinWallets: new BitcoinWallets([wallet])
        );
        var priceProvider = new StubHistoricalBitcoinPriceProvider(50_000m);
        var systemClock = new StubSystemClock(today);

        // Act
        var spots = (await portfolio.CalculatePortfolioValueChartAsync(priceProvider, systemClock))
            .OrderBy(x => x.Date)
            .ToList();

        // Assert: a line with a point per day, ending on the received bitcoin.
        Assert.Equal(2, spots.Count);
        Assert.Equal(0m, spots[0].PortfolioValue.Amount);
        Assert.Equal(50_000m, spots[^1].PortfolioValue.Amount);
    }

    [Fact]
    public async Task CalculatePortfolioValueChartAsync_IgnoresNonBuySellManualTransactions()
    {
        // Arrange: a manual "received" row must not subtract from the charted holdings, matching the
        // summary which only counts buys and sells.
        var portfolio = new Portfolio(
            _portfolioId,
            new ManualTransactions(
            [
                CreateTransaction(TransactionType.Buy, 50_000m, 1m, _receivedAt),
                CreateTransaction(TransactionType.Received, 25_000m, 0.5m, _sentAt)
            ]),
            _userId
        );
        var priceProvider = new StubHistoricalBitcoinPriceProvider(50_000m);
        var systemClock = new StubSystemClock(_sentAt.AddDays(5));

        // Act
        var spots = (await portfolio.CalculatePortfolioValueChartAsync(priceProvider, systemClock))
            .OrderBy(x => x.Date)
            .ToList();

        // Assert
        Assert.Equal(50_000m, spots[^1].PortfolioValue.Amount);
        Assert.Equal(
            portfolio.GetSummaryReport(new FiatAmount(50_000m, FiatCurrency.UsDollar)).PortfolioValue.Amount,
            spots[^1].PortfolioValue.Amount
        );
    }

    [Fact]
    public void GetSummaryReport_IsStableAcrossRepeatedCalculations()
    {
        // Arrange
        var portfolio = CreatePortfolio(treatTransactionsAsInvestments: true);
        var price = new FiatAmount(50_000m, FiatCurrency.UsDollar);

        // Act
        var first = portfolio.GetSummaryReport(price);
        var second = portfolio.GetSummaryReport(price);

        // Assert
        Assert.Equal(first.TotalBitcoin.Amount, second.TotalBitcoin.Amount);
        Assert.Equal(first.FiatNetInvested.Amount, second.FiatNetInvested.Amount);
    }

    [Fact]
    public async Task CalculatePortfolioValueChartAsync_WhenWalletTreatsTransactionsAsInvestments_IncludesWalletTransactions()
    {
        // Arrange
        var portfolio = CreatePortfolio(treatTransactionsAsInvestments: true);
        var priceProvider = new StubHistoricalBitcoinPriceProvider(50_000m);
        var systemClock = new StubSystemClock(_sentAt.AddDays(5));

        // Act
        var spots = (await portfolio.CalculatePortfolioValueChartAsync(priceProvider, systemClock))
            .OrderBy(x => x.Date)
            .ToList();

        // Assert
        Assert.NotEmpty(spots);

        var receivedDay = spots.Single(x => x.Date == DateOnly.FromDateTime(_receivedAt.UtcDateTime));
        Assert.Equal(25_000m, receivedDay.PortfolioValue.Amount);

        var sentDay = spots.Single(x => x.Date == DateOnly.FromDateTime(_sentAt.UtcDateTime));
        Assert.Equal(15_000m, sentDay.PortfolioValue.Amount);
    }

    [Fact]
    public async Task CalculatePortfolioValueChartAsync_WhenWalletDoesNotTreatTransactionsAsInvestments_ReturnsEmptyChart()
    {
        // Arrange
        var portfolio = CreatePortfolio(treatTransactionsAsInvestments: false);
        var priceProvider = new StubHistoricalBitcoinPriceProvider(50_000m);
        var systemClock = new StubSystemClock(_sentAt.AddDays(5));

        // Act
        var spots = (await portfolio.CalculatePortfolioValueChartAsync(priceProvider, systemClock)).ToList();

        // Assert
        Assert.Equal(2, spots.Count);
        Assert.All(spots, spot => Assert.Equal(0m, spot.PortfolioValue.Amount));
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task ConnectBitcoinWallet_StoresTreatTransactionsAsInvestmentsFlag(bool treatTransactionsAsInvestments)
    {
        // Arrange
        var portfolio = new Portfolio(_portfolioId, new ManualTransactions([]), _userId);

        // Act
        var result = await portfolio.ConnectBitcoinWallet(
            new BitcoinAddress("1BoatSLRHtKNngkdXEeobR76b53LETtpyT"),
            new WalletName("Wallet"),
            new StubBitcoinBlockchainService(),
            new StubHistoricalBitcoinPriceProvider(50_000m),
            treatTransactionsAsInvestments: treatTransactionsAsInvestments
        );

        // Assert
        Assert.True(result.IsSuccess);
        var wallet = Assert.Single(portfolio.BitcoinWallets);
        Assert.Equal(treatTransactionsAsInvestments, wallet.TreatTransactionsAsInvestments);
    }

    [Fact]
    public void GetSummaryReport_UsesBlockchainTransactionDisplayAmountsAndSource()
    {
        // Arrange
        var received = CreateBlockchainTransaction(
            TransactionType.Received,
            0.5m,
            fiatValue: 25_000m,
            marketPrice: 50_000m,
            timestamp: _receivedAt,
            displayCurrency: FiatCurrency.Euro,
            fiatValueInDisplayCurrency: 23_000m
        );
        var sent = CreateBlockchainTransaction(
            TransactionType.Sent,
            0.2m,
            fiatValue: 12_000m,
            marketPrice: 60_000m,
            timestamp: _sentAt,
            displayCurrency: FiatCurrency.Euro,
            fiatValueInDisplayCurrency: 9_000m
        );
        var wallet = new BitcoinWallet(
            _walletId,
            _portfolioId,
            new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa"),
            new WalletName("Wallet"),
            BlockchainNetwork.BitcoinMainnet,
            _receivedAt,
            new BitcoinAmount(0.3m),
            [received, sent],
            treatTransactionsAsInvestments: true
        );
        var portfolio = new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            _userId,
            displayCurrency: FiatCurrency.Euro,
            bitcoinWallets: new BitcoinWallets([wallet])
        );

        // Act
        var summary = portfolio.GetSummaryReport(new FiatAmount(50_000m, FiatCurrency.Euro));

        // Assert
        Assert.Equal(FiatCurrency.Euro.Id, summary.FiatNetInvested.FiatCurrency.Id);
        Assert.Equal(14_000m, summary.FiatNetInvested.Amount);

        // The projection keeps the blockchain transaction's own source and id.
        var investmentTransactions = portfolio.ManualTransactions.NonRemovedTransactions.ToList();
        Assert.Empty(investmentTransactions);
        Assert.Equal("Wallet", received.TransactionSource.Name);
        Assert.Equal(_walletId.Value.ToString(), received.TransactionSource.Identifier);
    }

    private Portfolio CreatePortfolio(
        bool treatTransactionsAsInvestments,
        IReadOnlyCollection<Transaction>? manualTransactions = null
    )
    {
        var wallet = CreateWallet(treatTransactionsAsInvestments);

        return new Portfolio(
            _portfolioId,
            new ManualTransactions(manualTransactions ?? []),
            _userId,
            displayCurrency: FiatCurrency.UsDollar,
            bitcoinWallets: new BitcoinWallets([wallet])
        );
    }

    private BitcoinWallet CreateWallet(
        bool treatTransactionsAsInvestments,
        decimal balance = 0.3m,
        IReadOnlyCollection<BlockchainTransaction>? transactions = null
    )
    {
        return new BitcoinWallet(
            _walletId,
            _portfolioId,
            new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa"),
            new WalletName("Wallet"),
            BlockchainNetwork.BitcoinMainnet,
            _receivedAt,
            new BitcoinAmount(balance),
            transactions ??
            [
                CreateBlockchainTransaction(
                    TransactionType.Received,
                    0.5m,
                    fiatValue: 25_000m,
                    marketPrice: 50_000m,
                    timestamp: _receivedAt
                ),
                CreateBlockchainTransaction(
                    TransactionType.Sent,
                    0.2m,
                    fiatValue: 12_000m,
                    marketPrice: 60_000m,
                    timestamp: _sentAt
                )
            ],
            treatTransactionsAsInvestments: treatTransactionsAsInvestments
        );
    }

    private BlockchainTransaction CreateBlockchainTransaction(
        TransactionType type,
        decimal btcAmount,
        decimal fiatValue,
        decimal marketPrice,
        DateTimeOffset timestamp,
        FiatCurrency? displayCurrency = null,
        decimal? fiatValueInDisplayCurrency = null
    )
    {
        displayCurrency ??= FiatCurrency.UsDollar;

        return new BlockchainTransaction(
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
            MarketPriceInUsd: new FiatAmount(marketPrice, FiatCurrency.UsDollar),
            TransactionSource: TransactionSource.FromWallet(_walletId, "Wallet"),
            FiatAmountInDisplayCurrency: new FiatAmount(
                fiatValueInDisplayCurrency ?? fiatValue,
                displayCurrency
            ),
            TransactionFee: BitcoinAmount.Zero,
            Note: null
        );
    }

    private Transaction CreateTransaction(
        TransactionType type,
        decimal fiatAmount,
        decimal btcAmount,
        DateTimeOffset timestamp
    ) =>
        new(
            PortfolioId: _portfolioId,
            Id: new TransactionId(Guid.NewGuid()),
            Type: type,
            FiatAmountInUsd: new FiatAmount(fiatAmount, FiatCurrency.UsDollar),
            BtcAmount: new BitcoinAmount(btcAmount),
            Timestamp: timestamp,
            MarketPriceInUsd: new FiatAmount(fiatAmount / btcAmount, FiatCurrency.UsDollar),
            TransactionSource: TransactionSource.FromWallet(_walletId, "Wallet"),
            FiatAmountInDisplayCurrency: new FiatAmount(fiatAmount, FiatCurrency.UsDollar)
        );

    private sealed class StubBitcoinBlockchainService : IBitcoinBlockchainService
    {
        public Task<IReadOnlyCollection<BlockchainTransaction>> GetTransactionsAsync(
            IBitcoinWallet wallet,
            CancellationToken cancellationToken = default
        ) => Task.FromResult<IReadOnlyCollection<BlockchainTransaction>>([]);

        public Task<BitcoinAmount> GetCurrentBalanceAsync(
            BitcoinAddress walletAddress,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(BitcoinAmount.Zero);
    }

    private sealed class StubSystemClock(DateTimeOffset utcNow) : ISystemClock
    {
        public DateTimeOffset UtcNow { get; } = utcNow;
    }

    private sealed class StubHistoricalBitcoinPriceProvider(decimal price) : IHistoricalBitcoinPriceProvider
    {
        public Task<IBitcoinPrice> GetHistoricalPriceOnDateAsync(
            FiatCurrency fiatCurrency,
            DateOnly date,
            CancellationToken cancellationToken = default
        ) => Task.FromResult<IBitcoinPrice>(new StubBitcoinPrice(date, fiatCurrency, price));

        public Task<Dictionary<DateOnly, IBitcoinPrice>> GetHistoricalPriceOfDateIntervalAsync(
            FiatCurrency fiatCurrency,
            DateOnly startDate,
            DateOnly endDate,
            CancellationToken cancellationToken = default
        )
        {
            var result = new Dictionary<DateOnly, IBitcoinPrice>();
            for (var date = startDate; date <= endDate; date = date.AddDays(1))
            {
                result[date] = new StubBitcoinPrice(date, fiatCurrency, price);
            }

            return Task.FromResult(result);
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
}
