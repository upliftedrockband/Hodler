using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models.Transactions;

public interface IManualTransactions : IReadOnlyCollection<Transaction>
{
    IManualTransactions NonRemovedTransactions { get; }
    IManualTransactions BuyTransactions { get; }
    IManualTransactions SellTransactions { get; }
    BitcoinAmount NetBitcoinAmount { get; }
    FiatAmount NetInvestedFiatAmountInDisplayCurrency { get; }

    Task<PortfolioSummaryInfo> GetSummaryReportAsync(
        ICurrentBitcoinPriceProvider currentBitcoinPriceProvider,
        FiatCurrency displayCurrency,
        int taxExemptionMinimumHoldingPeriod,
        CancellationToken cancellationToken = default
    );

    PortfolioSummaryInfo GetSummaryReport(
        FiatAmount currentBtcPriceInDisplayCurrency,
        FiatCurrency displayCurrency,
        int taxExemptionMinimumHoldingPeriod
    );

    SyncResult<IManualTransactions> Sync(List<Transaction> newTransactions);

    Task<IManualTransactions> ChangeDisplayCurrencyAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        FiatCurrency newDisplayCurrency,
        CancellationToken cancellationToken = default
    );

    IManualTransactions MarkAsRemoved(TransactionId transactionId);

    IManualTransactions MarkAsRemoved(IEnumerable<TransactionId> transactionIds);
    IManualTransactions Remove(IEnumerable<TransactionId> transactionIds);

    bool AlreadyExists(Transaction newTransaction);
}