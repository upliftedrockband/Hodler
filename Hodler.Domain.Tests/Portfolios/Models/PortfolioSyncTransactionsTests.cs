using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class PortfolioSyncTransactionsTests
{
    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly IHistoricalBitcoinPriceProvider _priceProvider = new StubHistoricalBitcoinPriceProvider();
    private readonly DateTimeOffset _timestamp = new(2025, 1, 1, 12, 0, 0, TimeSpan.Zero);
    private readonly UserId _userId = new(Guid.NewGuid());

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_WithNewTransactions_AddsThemToPortfolio()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var info1 = CreateTransactionInfo(1000m, 0.5m, _timestamp);
        var info2 = CreateTransactionInfo(2000m, 1.0m, _timestamp.AddDays(1));

        // Act
        var result = await portfolio.SyncTransactionsFromExchangeAsync([info1, info2], _priceProvider, CryptoExchangeName.BitPanda);

        // Assert
        Assert.True(result.Changed);
        Assert.Equal(2, result.CurrentState.ManualTransactions.Count);
        Assert.True(result.CurrentState.IsExchangeConnected(CryptoExchangeName.BitPanda));
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_WithDuplicateTransactions_DoesNotAddThem()
    {
        // Arrange
        var info1 = CreateTransactionInfo(1000m, 0.5m, _timestamp);
        var portfolio = CreatePortfolio();
        var firstSync = await portfolio.SyncTransactionsFromExchangeAsync([info1], _priceProvider, CryptoExchangeName.BitPanda);

        // Act
        var result = await firstSync.CurrentState.SyncTransactionsFromExchangeAsync([info1], _priceProvider, CryptoExchangeName.BitPanda);

        // Assert
        Assert.False(result.Changed);
        Assert.Single(result.CurrentState.ManualTransactions);
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_IsIdempotent_CallingTwiceWithSameDataProducesSameResult()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var info1 = CreateTransactionInfo(1000m, 0.5m, _timestamp);
        var info2 = CreateTransactionInfo(2000m, 1.0m, _timestamp.AddDays(1));
        var infos = new[] { info1, info2 };

        // Act - First sync
        var result1 = await portfolio.SyncTransactionsFromExchangeAsync(infos, _priceProvider, CryptoExchangeName.BitPanda);

        // Act - Second sync with same data
        var result2 = await result1.CurrentState.SyncTransactionsFromExchangeAsync(infos, _priceProvider, CryptoExchangeName.BitPanda);

        // Assert
        Assert.True(result1.Changed, "First sync should report changes");
        Assert.False(result2.Changed, "Second sync should report no changes");
        Assert.Equal(result1.CurrentState.ManualTransactions.Count, result2.CurrentState.ManualTransactions.Count);
        Assert.Equal(2, result2.CurrentState.ManualTransactions.Count);

        // Verify portfolio state is identical
        Assert.Equal(result1.CurrentState.ManualTransactions.Count, result2.CurrentState.ManualTransactions.Count);
        Assert.True(result2.CurrentState.IsExchangeConnected(CryptoExchangeName.BitPanda));
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_IsIdempotent_CallingMultipleTimesDoesNotChangeState()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var info = CreateTransactionInfo(1000m, 0.5m, _timestamp);
        var infos = new[] { info };

        // Act - Sync multiple times
        var result1 = await portfolio.SyncTransactionsFromExchangeAsync(infos, _priceProvider, CryptoExchangeName.Kraken);
        var result2 = await result1.CurrentState.SyncTransactionsFromExchangeAsync(infos, _priceProvider, CryptoExchangeName.Kraken);
        var result3 = await result2.CurrentState.SyncTransactionsFromExchangeAsync(infos, _priceProvider, CryptoExchangeName.Kraken);
        var result4 = await result3.CurrentState.SyncTransactionsFromExchangeAsync(infos, _priceProvider, CryptoExchangeName.Kraken);

        // Assert
        Assert.True(result1.Changed, "First sync should report changes");
        Assert.False(result2.Changed, "Second sync should report no changes");
        Assert.False(result3.Changed, "Third sync should report no changes");
        Assert.False(result4.Changed, "Fourth sync should report no changes");

        Assert.Single(result1.CurrentState.ManualTransactions);
        Assert.Single(result2.CurrentState.ManualTransactions);
        Assert.Single(result3.CurrentState.ManualTransactions);
        Assert.Single(result4.CurrentState.ManualTransactions);
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_WithEmptyList_ConnectsExchangeButAddsNoTransactions()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act
        var result = await portfolio.SyncTransactionsFromExchangeAsync([], _priceProvider, CryptoExchangeName.BitPanda);

        // Assert
        Assert.False(result.Changed);
        Assert.Empty(result.CurrentState.ManualTransactions);
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_WithEmptyList_IsIdempotent()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act - First sync with empty list
        var result1 = await portfolio.SyncTransactionsFromExchangeAsync([], _priceProvider, CryptoExchangeName.BitPanda);

        // Act - Second sync with empty list
        var result2 = await result1.CurrentState.SyncTransactionsFromExchangeAsync([], _priceProvider, CryptoExchangeName.BitPanda);

        // Assert
        Assert.False(result1.Changed);
        Assert.False(result2.Changed);
        Assert.Empty(result1.CurrentState.ManualTransactions);
        Assert.Empty(result2.CurrentState.ManualTransactions);
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_WithPartiallyNewTransactions_AddsOnlyNewOnes()
    {
        // Arrange
        var info1 = CreateTransactionInfo(1000m, 0.5m, _timestamp);
        var info2 = CreateTransactionInfo(2000m, 1.0m, _timestamp.AddDays(1));
        var info3 = CreateTransactionInfo(3000m, 1.5m, _timestamp.AddDays(2));

        var portfolio = CreatePortfolio();
        var firstSync = await portfolio.SyncTransactionsFromExchangeAsync([info1], _priceProvider, CryptoExchangeName.BitPanda);

        // Act
        var result = await firstSync.CurrentState.SyncTransactionsFromExchangeAsync(
            [info1, info2, info3],
            _priceProvider,
            CryptoExchangeName.BitPanda
        );

        // Assert
        Assert.True(result.Changed);
        Assert.Equal(3, result.CurrentState.ManualTransactions.Count);
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_WithDifferentExchanges_ConnectsBothExchanges()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var info1 = CreateTransactionInfo(1000m, 0.5m, _timestamp);
        var info2 = CreateTransactionInfo(2000m, 1.0m, _timestamp.AddDays(1));

        // Act
        var result1 = await portfolio.SyncTransactionsFromExchangeAsync([info1], _priceProvider, CryptoExchangeName.BitPanda);
        var result2 = await result1.CurrentState.SyncTransactionsFromExchangeAsync([info2], _priceProvider, CryptoExchangeName.Kraken);

        // Assert
        Assert.True(result1.Changed);
        Assert.True(result2.Changed);
        Assert.Equal(2, result2.CurrentState.ManualTransactions.Count);
        Assert.True(result2.CurrentState.IsExchangeConnected(CryptoExchangeName.BitPanda));
        Assert.True(result2.CurrentState.IsExchangeConnected(CryptoExchangeName.Kraken));
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_WhenExchangeAlreadyConnected_DoesNotDuplicateConnection()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var info1 = CreateTransactionInfo(1000m, 0.5m, _timestamp);
        var info2 = CreateTransactionInfo(2000m, 1.0m, _timestamp.AddDays(1));

        // Act
        var result1 = await portfolio.SyncTransactionsFromExchangeAsync([info1], _priceProvider, CryptoExchangeName.BitPanda);
        var result2 = await result1.CurrentState.SyncTransactionsFromExchangeAsync([info2], _priceProvider, CryptoExchangeName.BitPanda);

        // Assert
        Assert.True(result1.Changed);
        Assert.True(result2.Changed);
        Assert.Equal(2, result2.CurrentState.ManualTransactions.Count);
        Assert.True(result2.CurrentState.IsExchangeConnected(CryptoExchangeName.BitPanda));
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_WithMixedNewAndExistingTransactions_IsIdempotent()
    {
        // Arrange
        var info1 = CreateTransactionInfo(1000m, 0.5m, _timestamp);
        var info2 = CreateTransactionInfo(2000m, 1.0m, _timestamp.AddDays(1));
        var info3 = CreateTransactionInfo(3000m, 1.5m, _timestamp.AddDays(2));

        var portfolio = CreatePortfolio();
        var firstSync = await portfolio.SyncTransactionsFromExchangeAsync([info1], _priceProvider, CryptoExchangeName.BitPanda);
        var allInfos = new[] { info1, info2, info3 };

        // Act - First sync with all transactions
        var result1 = await firstSync.CurrentState.SyncTransactionsFromExchangeAsync(allInfos, _priceProvider, CryptoExchangeName.BitPanda);

        // Act - Second sync with same transactions
        var result2 = await result1.CurrentState.SyncTransactionsFromExchangeAsync(allInfos, _priceProvider, CryptoExchangeName.BitPanda);

        // Act - Third sync with same transactions
        var result3 = await result2.CurrentState.SyncTransactionsFromExchangeAsync(allInfos, _priceProvider, CryptoExchangeName.BitPanda);

        // Assert
        Assert.True(result1.Changed, "First sync should add new transactions");
        Assert.False(result2.Changed, "Second sync should detect no changes");
        Assert.False(result3.Changed, "Third sync should detect no changes");

        Assert.Equal(3, result1.CurrentState.ManualTransactions.Count);
        Assert.Equal(3, result2.CurrentState.ManualTransactions.Count);
        Assert.Equal(3, result3.CurrentState.ManualTransactions.Count);
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_WithNullTransactions_ThrowsArgumentNullException()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act & Assert
        await Assert.ThrowsAsync<ArgumentNullException>(() =>
            portfolio.SyncTransactionsFromExchangeAsync(null!, _priceProvider, CryptoExchangeName.BitPanda));
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_ReturnsCorrectChangedFlag_WhenNoNewTransactions()
    {
        // Arrange
        var info = CreateTransactionInfo(1000m, 0.5m, _timestamp);
        var portfolio = CreatePortfolio();
        var firstSync = await portfolio.SyncTransactionsFromExchangeAsync([info], _priceProvider, CryptoExchangeName.BitPanda);

        // Act
        var result = await firstSync.CurrentState.SyncTransactionsFromExchangeAsync([info], _priceProvider, CryptoExchangeName.BitPanda);

        // Assert
        Assert.False(result.Changed);
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_ReturnsCorrectChangedFlag_WhenHasNewTransactions()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var info = CreateTransactionInfo(1000m, 0.5m, _timestamp);

        // Act
        var result = await portfolio.SyncTransactionsFromExchangeAsync([info], _priceProvider, CryptoExchangeName.BitPanda);

        // Assert
        Assert.True(result.Changed);
    }

    [Fact]
    public async Task SyncTransactionsFromExchangeAsync_WithTransactionsInDifferentOrder_IsIdempotent()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var info1 = CreateTransactionInfo(1000m, 0.5m, _timestamp);
        var info2 = CreateTransactionInfo(2000m, 1.0m, _timestamp.AddDays(1));
        var info3 = CreateTransactionInfo(3000m, 1.5m, _timestamp.AddDays(2));

        // Act - First sync with one order
        var result1 = await portfolio.SyncTransactionsFromExchangeAsync(
            [info1, info2, info3],
            _priceProvider,
            CryptoExchangeName.BitPanda
        );

        // Act - Second sync with different order (should detect duplicates)
        var result2 = await result1.CurrentState.SyncTransactionsFromExchangeAsync(
            [info3, info1, info2],
            _priceProvider,
            CryptoExchangeName.BitPanda
        );

        // Assert
        Assert.True(result1.Changed);
        Assert.False(result2.Changed, "Should detect all transactions already exist regardless of order");
        Assert.Equal(3, result2.CurrentState.ManualTransactions.Count);
    }

    private Portfolio CreatePortfolio()
    {
        return new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            _userId
        );
    }

    private TransactionInfo CreateTransactionInfo(
        decimal fiatAmount,
        decimal btcAmount,
        DateTimeOffset timestamp,
        TransactionType type = TransactionType.Buy,
        FiatCurrency? currency = null
    )
    {
        currency ??= FiatCurrency.UsDollar;
        var marketPrice = fiatAmount / btcAmount;

        return new TransactionInfo(
            Id: new TransactionId(Guid.NewGuid()),
            Type: type,
            FiatAmount: new FiatAmount(fiatAmount, currency),
            BtcAmount: new BitcoinAmount(btcAmount),
            MarketPrice: new FiatAmount(marketPrice, currency),
            Timestamp: timestamp,
            TransactionSource: TransactionSource.FromExchange(CryptoExchangeName.BitPanda)
        );
    }

    /// <summary>
    /// Stub that returns a fixed USD price for any date/currency, sufficient for sync tests.
    /// </summary>
    private class StubHistoricalBitcoinPriceProvider : IHistoricalBitcoinPriceProvider
    {
        private const decimal FixedBtcPriceUsd = 50_000m;

        public Task<IBitcoinPrice> GetHistoricalPriceOnDateAsync(
            FiatCurrency fiatCurrency,
            DateOnly date,
            CancellationToken cancellationToken = default
        )
        {
            IBitcoinPrice price = new StubBitcoinPrice(date, fiatCurrency, FixedBtcPriceUsd);
            return Task.FromResult(price);
        }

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
                result[date] = new StubBitcoinPrice(date, fiatCurrency, FixedBtcPriceUsd);
            }

            return Task.FromResult(result);
        }

        private record StubBitcoinPrice(DateOnly Date, FiatCurrency Currency, decimal PriceAmount) : IBitcoinPrice
        {
            public FiatAmount Price => new(PriceAmount, Currency);
            public FiatAmount? Open => null;
            public FiatAmount? High => null;
            public FiatAmount? Low => null;
            public FiatAmount Close => Price;
            public FiatAmount? Volume => null;
            public bool Equals(IBitcoinPrice? other) => other is not null && Date == other.Date && Equals(Currency, other.Currency);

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