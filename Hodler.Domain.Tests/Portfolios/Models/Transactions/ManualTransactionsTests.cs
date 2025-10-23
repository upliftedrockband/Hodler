using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Tests.Portfolios.Models.Transactions;

public class ManualTransactionsTests
{
    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly DateTimeOffset _timestamp = DateTimeOffset.UtcNow;

    [Fact]
    public void AlreadyExists_WhenExactMatchExists_ReturnsTrue()
    {
        // Arrange
        var transaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionSource: TransactionSource.FromWallet(new BitcoinWalletId(Guid.NewGuid()), "Test Wallet"),
            transactionFee: new BitcoinAmount(0.0001m)
        );

        var manualTransactions = new ManualTransactions(new[] { transaction });

        // Act
        var result = manualTransactions.AlreadyExists(transaction);

        // Assert
        Assert.True(result);
    }

    [Fact]
    public void AlreadyExists_WhenDifferentTimestamp_ReturnsFalse()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp
        );

        var newTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp.AddMinutes(1) // Different timestamp
        );

        var manualTransactions = new ManualTransactions(new[] { existingTransaction });

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void AlreadyExists_WhenDifferentFiatAmount_ReturnsFalse()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp
        );

        var newTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1500m, // Different fiat amount
            btcAmount: 0.5m,
            timestamp: _timestamp
        );

        var manualTransactions = new ManualTransactions(new[] { existingTransaction });

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void AlreadyExists_WhenDifferentBtcAmount_ReturnsFalse()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp
        );

        var newTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.75m, // Different BTC amount
            timestamp: _timestamp
        );

        var manualTransactions = new ManualTransactions(new[] { existingTransaction });

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void AlreadyExists_WhenDifferentType_ReturnsFalse()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp
        );

        var newTransaction = CreateTransaction(
            type: TransactionType.Sell, // Different type
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp
        );

        var manualTransactions = new ManualTransactions(new[] { existingTransaction });

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void AlreadyExists_WhenDifferentTransactionSource_ReturnsFalse()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionSource: TransactionSource.FromWallet(new BitcoinWalletId(Guid.NewGuid()), "Wallet 1")
        );

        var newTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionSource: TransactionSource.FromWallet(new BitcoinWalletId(Guid.NewGuid()), "Wallet 2") // Different source
        );

        var manualTransactions = new ManualTransactions(new[] { existingTransaction });

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void AlreadyExists_WhenDifferentTransactionFee_ReturnsFalse()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionFee: new BitcoinAmount(0.0001m)
        );

        var newTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionFee: new BitcoinAmount(0.0002m) // Different fee
        );

        var manualTransactions = new ManualTransactions(new[] { existingTransaction });

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void AlreadyExists_WhenBothTransactionFeesAreNull_ReturnsTrue()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionFee: null
        );

        var newTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionFee: null
        );

        var manualTransactions = new ManualTransactions(new[] { existingTransaction });

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.True(result);
    }

    [Fact]
    public void AlreadyExists_WhenOneTransactionFeeIsNull_ReturnsFalse()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionFee: new BitcoinAmount(0.0001m)
        );

        var newTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionFee: null // One is null
        );

        var manualTransactions = new ManualTransactions(new[] { existingTransaction });

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void AlreadyExists_WhenBothTransactionSourcesAreNull_ReturnsTrue()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionSource: null
        );

        var newTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionSource: null
        );

        var manualTransactions = new ManualTransactions(new[] { existingTransaction });

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.True(result);
    }

    [Fact]
    public void AlreadyExists_WhenOneTransactionSourceIsNull_ReturnsFalse()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionSource: TransactionSource.FromWallet(new BitcoinWalletId(Guid.NewGuid()), "Wallet")
        );

        var newTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            transactionSource: null // One is null
        );

        var manualTransactions = new ManualTransactions(new[] { existingTransaction });

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void AlreadyExists_WithEmptyCollection_ReturnsFalse()
    {
        // Arrange
        var manualTransactions = new ManualTransactions(Array.Empty<Transaction>());

        var newTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp
        );

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void AlreadyExists_WithMultipleTransactions_FindsMatch()
    {
        // Arrange
        var transaction1 = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp
        );

        var transaction2 = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 2000m,
            btcAmount: 1.0m,
            timestamp: _timestamp.AddDays(1)
        );

        var transaction3 = CreateTransaction(
            type: TransactionType.Sell,
            fiatAmount: 1500m,
            btcAmount: 0.75m,
            timestamp: _timestamp.AddDays(2)
        );

        var manualTransactions = new ManualTransactions(new[] { transaction1, transaction2, transaction3 });

        // Act
        var result = manualTransactions.AlreadyExists(transaction2);

        // Assert
        Assert.True(result);
    }

    [Fact]
    public void AlreadyExists_WhenDifferentCurrency_ReturnsFalse()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            currency: FiatCurrency.UsDollar
        );

        var newTransaction = CreateTransaction(
            type: TransactionType.Buy,
            fiatAmount: 1000m,
            btcAmount: 0.5m,
            timestamp: _timestamp,
            currency: FiatCurrency.Euro // Different currency
        );

        var manualTransactions = new ManualTransactions(new[] { existingTransaction });

        // Act
        var result = manualTransactions.AlreadyExists(newTransaction);

        // Assert
        Assert.False(result);
    }

    private Transaction CreateTransaction(
        TransactionType type,
        decimal fiatAmount,
        decimal btcAmount,
        DateTimeOffset timestamp,
        ITransactionSource? transactionSource = null,
        BitcoinAmount? transactionFee = null,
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
            TransactionSource: transactionSource,
            TransactionFee: transactionFee
        );
    }
}