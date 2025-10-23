using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class PortfolioSyncTransactionsTests
{
    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly DateTimeOffset _timestamp = new(2025, 1, 1, 12, 0, 0, TimeSpan.Zero);
    private readonly UserId _userId = new(Guid.NewGuid());

    [Fact]
    public void SyncTransactions_WithNewTransactions_AddsThemToPortfolio()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var transaction1 = CreateTransaction(1000m, 0.5m, _timestamp);
        var transaction2 = CreateTransaction(2000m, 1.0m, _timestamp.AddDays(1));

        // Act
        var result = portfolio.SyncTransactions(new[] { transaction1, transaction2 }, CryptoExchangeName.BitPanda);

        // Assert
        Assert.True(result.Changed);
        Assert.Equal(2, result.CurrentState.ManualTransactions.Count);
        Assert.True(result.CurrentState.IsConnectedExchangesConnected(CryptoExchangeName.BitPanda));
    }

    [Fact]
    public void SyncTransactions_WithDuplicateTransactions_DoesNotAddThem()
    {
        // Arrange
        var transaction1 = CreateTransaction(1000m, 0.5m, _timestamp);
        var portfolio = CreatePortfolio(new[] { transaction1 });

        // Act
        var result = portfolio.SyncTransactions(new[] { transaction1 }, CryptoExchangeName.BitPanda);

        // Assert
        Assert.False(result.Changed);
        Assert.Equal(1, result.CurrentState.ManualTransactions.Count);
    }

    [Fact]
    public void SyncTransactions_IsIdempotent_CallingTwiceWithSameDataProducesSameResult()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var transaction1 = CreateTransaction(1000m, 0.5m, _timestamp);
        var transaction2 = CreateTransaction(2000m, 1.0m, _timestamp.AddDays(1));
        var transactions = new[] { transaction1, transaction2 };

        // Act - First sync
        var result1 = portfolio.SyncTransactions(transactions, CryptoExchangeName.BitPanda);

        // Act - Second sync with same data
        var result2 = result1.CurrentState.SyncTransactions(transactions, CryptoExchangeName.BitPanda);

        // Assert
        Assert.True(result1.Changed, "First sync should report changes");
        Assert.False(result2.Changed, "Second sync should report no changes");
        Assert.Equal(result1.CurrentState.ManualTransactions.Count, result2.CurrentState.ManualTransactions.Count);
        Assert.Equal(2, result2.CurrentState.ManualTransactions.Count);

        // Verify portfolio state is identical
        Assert.Equal(result1.CurrentState.ManualTransactions.Count, result2.CurrentState.ManualTransactions.Count);
        Assert.True(result2.CurrentState.IsConnectedExchangesConnected(CryptoExchangeName.BitPanda));
    }

    [Fact]
    public void SyncTransactions_IsIdempotent_CallingMultipleTimesDoesNotChangeState()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var transaction = CreateTransaction(1000m, 0.5m, _timestamp);
        var transactions = new[] { transaction };

        // Act - Sync multiple times
        var result1 = portfolio.SyncTransactions(transactions, CryptoExchangeName.Kraken);
        var result2 = result1.CurrentState.SyncTransactions(transactions, CryptoExchangeName.Kraken);
        var result3 = result2.CurrentState.SyncTransactions(transactions, CryptoExchangeName.Kraken);
        var result4 = result3.CurrentState.SyncTransactions(transactions, CryptoExchangeName.Kraken);

        // Assert
        Assert.True(result1.Changed, "First sync should report changes");
        Assert.False(result2.Changed, "Second sync should report no changes");
        Assert.False(result3.Changed, "Third sync should report no changes");
        Assert.False(result4.Changed, "Fourth sync should report no changes");

        Assert.Equal(1, result1.CurrentState.ManualTransactions.Count);
        Assert.Equal(1, result2.CurrentState.ManualTransactions.Count);
        Assert.Equal(1, result3.CurrentState.ManualTransactions.Count);
        Assert.Equal(1, result4.CurrentState.ManualTransactions.Count);
    }

    [Fact]
    public void SyncTransactions_WithEmptyList_ConnectsExchangeButAddsNoTransactions()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act
        var result = portfolio.SyncTransactions(Array.Empty<Transaction>(), CryptoExchangeName.BitPanda);

        // Assert
        Assert.False(result.Changed);
        Assert.Equal(0, result.CurrentState.ManualTransactions.Count);
        Assert.True(result.CurrentState.IsConnectedExchangesConnected(CryptoExchangeName.BitPanda));
    }

    [Fact]
    public void SyncTransactions_WithEmptyList_IsIdempotent()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act - First sync with empty list
        var result1 = portfolio.SyncTransactions(Array.Empty<Transaction>(), CryptoExchangeName.BitPanda);

        // Act - Second sync with empty list
        var result2 = result1.CurrentState.SyncTransactions(Array.Empty<Transaction>(), CryptoExchangeName.BitPanda);

        // Assert
        Assert.False(result1.Changed);
        Assert.False(result2.Changed);
        Assert.Equal(0, result1.CurrentState.ManualTransactions.Count);
        Assert.Equal(0, result2.CurrentState.ManualTransactions.Count);
        Assert.True(result2.CurrentState.IsConnectedExchangesConnected(CryptoExchangeName.BitPanda));
    }

    [Fact]
    public void SyncTransactions_WithPartiallyNewTransactions_AddsOnlyNewOnes()
    {
        // Arrange
        var transaction1 = CreateTransaction(1000m, 0.5m, _timestamp);
        var transaction2 = CreateTransaction(2000m, 1.0m, _timestamp.AddDays(1));
        var transaction3 = CreateTransaction(3000m, 1.5m, _timestamp.AddDays(2));

        var portfolio = CreatePortfolio(new[] { transaction1 });

        // Act
        var result = portfolio.SyncTransactions(
            new[] { transaction1, transaction2, transaction3 },
            CryptoExchangeName.BitPanda
        );

        // Assert
        Assert.True(result.Changed);
        Assert.Equal(3, result.CurrentState.ManualTransactions.Count);
    }

    [Fact]
    public void SyncTransactions_WithDifferentExchanges_ConnectsBothExchanges()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var transaction1 = CreateTransaction(1000m, 0.5m, _timestamp);
        var transaction2 = CreateTransaction(2000m, 1.0m, _timestamp.AddDays(1));

        // Act
        var result1 = portfolio.SyncTransactions(new[] { transaction1 }, CryptoExchangeName.BitPanda);
        var result2 = result1.CurrentState.SyncTransactions(new[] { transaction2 }, CryptoExchangeName.Kraken);

        // Assert
        Assert.True(result1.Changed);
        Assert.True(result2.Changed);
        Assert.Equal(2, result2.CurrentState.ManualTransactions.Count);
        Assert.True(result2.CurrentState.IsConnectedExchangesConnected(CryptoExchangeName.BitPanda));
        Assert.True(result2.CurrentState.IsConnectedExchangesConnected(CryptoExchangeName.Kraken));
    }

    [Fact]
    public void SyncTransactions_WhenExchangeAlreadyConnected_DoesNotDuplicateConnection()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var transaction1 = CreateTransaction(1000m, 0.5m, _timestamp);
        var transaction2 = CreateTransaction(2000m, 1.0m, _timestamp.AddDays(1));

        // Act
        var result1 = portfolio.SyncTransactions(new[] { transaction1 }, CryptoExchangeName.BitPanda);
        var result2 = result1.CurrentState.SyncTransactions(new[] { transaction2 }, CryptoExchangeName.BitPanda);

        // Assert
        Assert.True(result1.Changed);
        Assert.True(result2.Changed);
        Assert.Equal(2, result2.CurrentState.ManualTransactions.Count);
        Assert.True(result2.CurrentState.IsConnectedExchangesConnected(CryptoExchangeName.BitPanda));
    }

    [Fact]
    public void SyncTransactions_WithMixedNewAndExistingTransactions_IsIdempotent()
    {
        // Arrange
        var transaction1 = CreateTransaction(1000m, 0.5m, _timestamp);
        var transaction2 = CreateTransaction(2000m, 1.0m, _timestamp.AddDays(1));
        var transaction3 = CreateTransaction(3000m, 1.5m, _timestamp.AddDays(2));

        var portfolio = CreatePortfolio(new[] { transaction1 });
        var allTransactions = new[] { transaction1, transaction2, transaction3 };

        // Act - First sync with all transactions
        var result1 = portfolio.SyncTransactions(allTransactions, CryptoExchangeName.BitPanda);

        // Act - Second sync with same transactions
        var result2 = result1.CurrentState.SyncTransactions(allTransactions, CryptoExchangeName.BitPanda);

        // Act - Third sync with same transactions
        var result3 = result2.CurrentState.SyncTransactions(allTransactions, CryptoExchangeName.BitPanda);

        // Assert
        Assert.True(result1.Changed, "First sync should add new transactions");
        Assert.False(result2.Changed, "Second sync should detect no changes");
        Assert.False(result3.Changed, "Third sync should detect no changes");

        Assert.Equal(3, result1.CurrentState.ManualTransactions.Count);
        Assert.Equal(3, result2.CurrentState.ManualTransactions.Count);
        Assert.Equal(3, result3.CurrentState.ManualTransactions.Count);
    }

    [Fact]
    public void SyncTransactions_WithNullTransactions_ThrowsArgumentNullException()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act & Assert
        Assert.Throws<ArgumentNullException>(() =>
            portfolio.SyncTransactions(null!, CryptoExchangeName.BitPanda));
    }

    [Fact]
    public void SyncTransactions_ReturnsCorrectChangedFlag_WhenNoNewTransactions()
    {
        // Arrange
        var transaction = CreateTransaction(1000m, 0.5m, _timestamp);
        var portfolio = CreatePortfolio(new[] { transaction });

        // Act
        var result = portfolio.SyncTransactions(new[] { transaction }, CryptoExchangeName.BitPanda);

        // Assert
        Assert.False(result.Changed);
    }

    [Fact]
    public void SyncTransactions_ReturnsCorrectChangedFlag_WhenHasNewTransactions()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var transaction = CreateTransaction(1000m, 0.5m, _timestamp);

        // Act
        var result = portfolio.SyncTransactions(new[] { transaction }, CryptoExchangeName.BitPanda);

        // Assert
        Assert.True(result.Changed);
    }

    [Fact]
    public void SyncTransactions_WithTransactionsInDifferentOrder_IsIdempotent()
    {
        // Arrange
        var portfolio = CreatePortfolio();
        var transaction1 = CreateTransaction(1000m, 0.5m, _timestamp);
        var transaction2 = CreateTransaction(2000m, 1.0m, _timestamp.AddDays(1));
        var transaction3 = CreateTransaction(3000m, 1.5m, _timestamp.AddDays(2));

        // Act - First sync with one order
        var result1 = portfolio.SyncTransactions(
            new[] { transaction1, transaction2, transaction3 },
            CryptoExchangeName.BitPanda
        );

        // Act - Second sync with different order (should detect duplicates)
        var result2 = result1.CurrentState.SyncTransactions(
            new[] { transaction3, transaction1, transaction2 },
            CryptoExchangeName.BitPanda
        );

        // Assert
        Assert.True(result1.Changed);
        Assert.False(result2.Changed, "Should detect all transactions already exist regardless of order");
        Assert.Equal(3, result2.CurrentState.ManualTransactions.Count);
    }

    private Portfolio CreatePortfolio(IEnumerable<Transaction>? initialTransactions = null)
    {
        var transactions = initialTransactions ?? Array.Empty<Transaction>();
        return new Portfolio(
            _portfolioId,
            new ManualTransactions(transactions),
            _userId
        );
    }

    private Transaction CreateTransaction(
        decimal fiatAmount,
        decimal btcAmount,
        DateTimeOffset timestamp,
        TransactionType type = TransactionType.Buy,
        FiatCurrency? currency = null
    )
    {
        currency ??= FiatCurrency.UsDollar;
        var marketPrice = fiatAmount / btcAmount;

        return new Transaction(
            PortfolioId: _portfolioId,
            Id: new TransactionId(Guid.NewGuid()),
            Type: type,
            FiatAmount: new FiatAmount(fiatAmount, currency),
            BtcAmount: new BitcoinAmount(btcAmount),
            Timestamp: timestamp,
            MarketPrice: new FiatAmount(marketPrice, currency),
            TransactionSource: null,
            TransactionFee: null
        );
    }
}