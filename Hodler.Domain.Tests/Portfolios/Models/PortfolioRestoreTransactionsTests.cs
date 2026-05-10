using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class PortfolioRestoreTransactionsTests
{
    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly UserId _userId = new(Guid.NewGuid());

    [Fact]
    public void RestoreTransactions_WithDuplicates_AddsOnlyUniqueTransactions()
    {
        // Arrange
        var existingTransaction = CreateTransaction(
            id: Guid.NewGuid(),
            timestamp: new DateTimeOffset(2025, 1, 1, 10, 0, 0, TimeSpan.Zero),
            fiatAmountInUsd: 1000m,
            btcAmount: 0.5m
        );
        var duplicateTransaction = CreateTransaction(
            id: Guid.NewGuid(),
            timestamp: existingTransaction.Timestamp,
            fiatAmountInUsd: existingTransaction.FiatAmountInUsd.Amount,
            btcAmount: existingTransaction.BtcAmount.Amount
        );
        var newTransaction = CreateTransaction(
            id: Guid.NewGuid(),
            timestamp: existingTransaction.Timestamp.AddDays(1),
            fiatAmountInUsd: 2000m,
            btcAmount: 1m
        );
        var portfolio = new Portfolio(_portfolioId, new ManualTransactions([existingTransaction]), _userId);

        // Act
        portfolio.RestoreTransactions([duplicateTransaction, newTransaction]);

        // Assert
        Assert.Equal(2, portfolio.ManualTransactions.Count);
        Assert.Contains(portfolio.ManualTransactions, transaction => transaction.Id == existingTransaction.Id);
        Assert.Contains(portfolio.ManualTransactions, transaction => transaction.Id == newTransaction.Id);
    }

    [Fact]
    public void RestoreTransactions_SortsTransactionsAfterRestore()
    {
        // Arrange
        var olderTransaction = CreateTransaction(
            id: Guid.NewGuid(),
            timestamp: new DateTimeOffset(2025, 1, 1, 10, 0, 0, TimeSpan.Zero),
            fiatAmountInUsd: 1000m,
            btcAmount: 0.5m
        );
        var newerTransaction = CreateTransaction(
            id: Guid.NewGuid(),
            timestamp: olderTransaction.Timestamp.AddDays(1),
            fiatAmountInUsd: 2000m,
            btcAmount: 1m
        );
        var portfolio = new Portfolio(_portfolioId, new ManualTransactions([]), _userId);

        // Act
        portfolio.RestoreTransactions([olderTransaction, newerTransaction]);

        // Assert
        var transactions = portfolio.ManualTransactions.ToList();
        Assert.Equal(newerTransaction.Id, transactions[0].Id);
        Assert.Equal(olderTransaction.Id, transactions[1].Id);
    }

    private Transaction CreateTransaction(
        Guid id,
        DateTimeOffset timestamp,
        decimal fiatAmountInUsd,
        decimal btcAmount
    ) =>
        Transaction.Restore(
            _portfolioId,
            new TransactionId(id),
            TransactionType.Buy,
            new FiatAmount(fiatAmountInUsd, FiatCurrency.UsDollar),
            new BitcoinAmount(btcAmount),
            timestamp,
            new FiatAmount(50000m, FiatCurrency.UsDollar),
            TransactionSource.FromExchange(CryptoExchangeName.BitPanda)
        );
}
