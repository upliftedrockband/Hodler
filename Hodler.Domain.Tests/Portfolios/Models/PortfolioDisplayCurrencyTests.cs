using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Events;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class PortfolioDisplayCurrencyTests
{
    private const decimal EuroPrice = 60_000m;
    private const decimal DollarPrice = 50_000m;

    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly UserId _userId = new(Guid.NewGuid());
    private readonly BitcoinWalletId _walletId = new(Guid.NewGuid());
    private readonly DateTimeOffset _receivedAt = new(2025, 1, 1, 12, 0, 0, TimeSpan.Zero);
    private readonly DateTimeOffset _sentAt = new(2025, 1, 2, 12, 0, 0, TimeSpan.Zero);

    [Fact]
    public void ChangeDisplayCurrency_WhenCurrencyIsUnchanged_ReturnsFalseAndEnqueuesNoEvent()
    {
        // Arrange
        var portfolio = CreatePortfolio(FiatCurrency.UsDollar);

        // Act
        var changed = portfolio.ChangeDisplayCurrency(FiatCurrency.UsDollar);

        // Assert
        Assert.False(changed);
        Assert.Equal(FiatCurrency.UsDollar.Id, portfolio.DisplayCurrency.Id);
        Assert.False(portfolio.DomainEventQueue.TryDequeueDomainEvent(out _));
    }

    [Fact]
    public void ChangeDisplayCurrency_WhenCurrencyChanges_EnqueuesDomainEventWithoutFetchingPrices()
    {
        // Arrange
        var portfolio = CreatePortfolio(FiatCurrency.UsDollar);

        // Act
        var changed = portfolio.ChangeDisplayCurrency(FiatCurrency.Euro);

        // Assert
        Assert.True(changed);
        Assert.Equal(FiatCurrency.Euro.Id, portfolio.DisplayCurrency.Id);
        Assert.True(portfolio.DomainEventQueue.TryDequeueDomainEvent(out var domainEvent));
        Assert.IsType<PortfolioDisplayCurrencyChanged>(domainEvent);
        Assert.IsAssignableFrom<IQueuedDomainEvent>(domainEvent);
    }

    [Fact]
    public async Task ChangeDisplayCurrencyAsync_RevaluesManualAndBlockchainTransactions()
    {
        // Arrange
        var manualTransaction = new Transaction(
            _portfolioId,
            new TransactionId(Guid.NewGuid()),
            TransactionType.Buy,
            new FiatAmount(10_000m, FiatCurrency.UsDollar),
            new BitcoinAmount(0.25m),
            _receivedAt,
            new FiatAmount(DollarPrice, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(10_000m, FiatCurrency.UsDollar)
        );
        var portfolio = CreatePortfolio(FiatCurrency.Euro, [manualTransaction]);
        var provider = new StubHistoricalBitcoinPriceProvider(EuroPrice);

        // Act
        var result = await portfolio.RecalculateDisplayCurrencyAsync(provider);

        // Assert
        Assert.True(result.IsSuccess);
        Assert.Equal(FiatCurrency.Euro.Id, portfolio.DisplayCurrency.Id);

        var storedManual = Assert.Single(portfolio.ManualTransactions);
        Assert.Equal(FiatCurrency.Euro.Id, storedManual.FiatAmountInDisplayCurrency.FiatCurrency.Id);
        Assert.Equal(0.25m * EuroPrice, storedManual.FiatAmountInDisplayCurrency.Amount);

        var wallet = Assert.Single(portfolio.BitcoinWallets);
        Assert.All(
            wallet.Transactions,
            transaction =>
            {
                Assert.Equal(FiatCurrency.Euro.Id, transaction.FiatAmountInDisplayCurrency.FiatCurrency.Id);
                Assert.Equal(
                    transaction.BtcAmount.Amount * EuroPrice,
                    transaction.FiatAmountInDisplayCurrency.Amount
                );
            }
        );
    }

    [Fact]
    public async Task RecalculateDisplayCurrencyAsync_WhenThereIsNothingToRevalue_ReturnsFailure()
    {
        // Arrange
        var portfolio = new Portfolio(_portfolioId, new ManualTransactions([]), _userId);
        var provider = new StubHistoricalBitcoinPriceProvider(EuroPrice);

        // Act
        var result = await portfolio.RecalculateDisplayCurrencyAsync(provider);

        // Assert
        Assert.False(result.IsSuccess);
        Assert.IsType<NoTransactionsToRecalculateFailure>(Assert.Single(result.Failures));
        Assert.Empty(portfolio.ManualTransactions);
        Assert.Empty(portfolio.BitcoinWallets);
    }

    [Fact]
    public async Task RecalculateDisplayCurrencyAsync_WhenRunTwice_IsIdempotentAndReportsNoChangeSecondTime()
    {
        // Arrange
        var portfolio = CreatePortfolio(FiatCurrency.Euro, [CreateManualTransaction(0.25m, 10_000m, _receivedAt)]);
        var provider = new StubHistoricalBitcoinPriceProvider(EuroPrice);

        // Act
        var first = await portfolio.RecalculateDisplayCurrencyAsync(provider);
        var manualTransactionsAfterFirstRun = portfolio.ManualTransactions;
        var bitcoinWalletsAfterFirstRun = portfolio.BitcoinWallets;

        var second = await portfolio.RecalculateDisplayCurrencyAsync(provider);

        // Assert
        Assert.True(first.IsSuccess);
        Assert.False(second.IsSuccess);
        Assert.Same(manualTransactionsAfterFirstRun, portfolio.ManualTransactions);
        Assert.Same(bitcoinWalletsAfterFirstRun, portfolio.BitcoinWallets);
    }

    [Fact]
    public async Task ManualTransactionsChangeDisplayCurrencyAsync_LeavesRemovedTransactionsUntouched()
    {
        // Arrange
        var active = CreateManualTransaction(0.5m, 25_000m, _receivedAt);
        var removed = CreateManualTransaction(0.2m, 12_000m, _sentAt) with { IsRemoved = true };
        var manualTransactions = new ManualTransactions([active, removed]);
        var provider = new StubHistoricalBitcoinPriceProvider(EuroPrice);

        // Act
        var updated = await manualTransactions.ChangeDisplayCurrencyAsync(provider, FiatCurrency.Euro);

        // Assert
        var updatedRemoved = Assert.Single(updated, transaction => transaction.IsRemoved);
        Assert.Equal(FiatCurrency.UsDollar.Id, updatedRemoved.FiatAmountInDisplayCurrency.FiatCurrency.Id);

        var updatedActive = Assert.Single(updated, transaction => !transaction.IsRemoved);
        Assert.Equal(0.5m * EuroPrice, updatedActive.FiatAmountInDisplayCurrency.Amount);
        Assert.Equal(FiatCurrency.Euro.Id, updatedActive.FiatAmountInDisplayCurrency.FiatCurrency.Id);
    }

    [Fact]
    public async Task ManualTransactionsChangeDisplayCurrencyAsync_WhenRunTwice_ReturnsSameInstance()
    {
        // Arrange
        var manualTransactions = new ManualTransactions([CreateManualTransaction(0.5m, 25_000m, _receivedAt)]);
        var provider = new StubHistoricalBitcoinPriceProvider(EuroPrice);

        // Act
        var first = await manualTransactions.ChangeDisplayCurrencyAsync(provider, FiatCurrency.Euro);
        var second = await first.ChangeDisplayCurrencyAsync(provider, FiatCurrency.Euro);

        // Assert
        Assert.NotSame(manualTransactions, first);
        Assert.Same(first, second);
    }

    [Fact]
    public async Task BitcoinWalletsChangeDisplayCurrencyAsync_WhenRunTwice_ReturnsSameInstance()
    {
        // Arrange
        var portfolio = CreatePortfolio(FiatCurrency.Euro);
        var wallets = portfolio.BitcoinWallets;
        var provider = new StubHistoricalBitcoinPriceProvider(EuroPrice);

        // Act
        var first = await wallets.ChangeDisplayCurrencyAsync(provider, FiatCurrency.Euro);
        var second = await first.ChangeDisplayCurrencyAsync(provider, FiatCurrency.Euro);

        // Assert
        Assert.NotSame(wallets, first);
        Assert.Same(first, second);
    }

    [Fact]
    public async Task BitcoinWalletsChangeDisplayCurrencyAsync_WithoutTransactions_ReturnsSameInstance()
    {
        // Arrange
        var wallet = new BitcoinWallet(
            _walletId,
            _portfolioId,
            new BitcoinAddresses([new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa")]),
            new WalletName("Wallet"),
            BlockchainNetwork.BitcoinMainnet,
            _receivedAt,
            BitcoinAmount.Zero,
            []
        );
        var wallets = new BitcoinWallets([wallet]);
        var provider = new StubHistoricalBitcoinPriceProvider(EuroPrice);

        // Act
        var updated = await wallets.ChangeDisplayCurrencyAsync(provider, FiatCurrency.Euro);

        // Assert
        Assert.Same(wallets, updated);
    }

    private Portfolio CreatePortfolio(
        FiatCurrency displayCurrency,
        IReadOnlyCollection<Transaction>? manualTransactions = null
    )
    {
        var wallet = new BitcoinWallet(
            _walletId,
            _portfolioId,
            new BitcoinAddresses([new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa")]),
            new WalletName("Wallet"),
            BlockchainNetwork.BitcoinMainnet,
            _receivedAt,
            new BitcoinAmount(0.3m),
            [
                CreateBlockchainTransaction(TransactionType.Received, 0.5m, 25_000m, _receivedAt),
                CreateBlockchainTransaction(TransactionType.Sent, 0.2m, 12_000m, _sentAt)
            ],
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

    private Transaction CreateManualTransaction(decimal btcAmount, decimal fiatAmount, DateTimeOffset timestamp) =>
        new(
            _portfolioId,
            new TransactionId(Guid.NewGuid()),
            TransactionType.Buy,
            new FiatAmount(fiatAmount, FiatCurrency.UsDollar),
            new BitcoinAmount(btcAmount),
            timestamp,
            new FiatAmount(DollarPrice, FiatCurrency.UsDollar),
            TransactionSource.Unknown,
            new FiatAmount(fiatAmount, FiatCurrency.UsDollar)
        );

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
