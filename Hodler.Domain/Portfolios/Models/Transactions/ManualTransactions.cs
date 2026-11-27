using System.Collections.ObjectModel;
using Corz.Extensions.DateTime;
using Corz.Extensions.Enumeration;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Models;
using ZLinq;

namespace Hodler.Domain.Portfolios.Models.Transactions;

public class ManualTransactions : ReadOnlyCollection<Transaction>, IManualTransactions
{
    public ManualTransactions(IEnumerable<Transaction> transactions)
        : base(EnsureIsValid(transactions))
    {
    }

    public IManualTransactions NonRemovedTransactions => new ManualTransactions(Items.Where(x => !x.IsRemoved));

    public IManualTransactions BuyTransactions => new ManualTransactions(NonRemovedTransactions.Where(x => x.Type == TransactionType.Buy));

    public IManualTransactions SellTransactions => new ManualTransactions(NonRemovedTransactions.Where(x => x.Type == TransactionType.Sell));

    public BitcoinAmount NetBitcoinAmount =>
        BuyTransactions.Sum(x => x.BtcAmount)
        - SellTransactions.Sum(x => x.BtcAmount);

    public FiatAmount NetInvestedFiatAmountInDisplayCurrency =>
        new(
            BuyTransactions.Sum(x => x.FiatAmountInDisplayCurrency?.Amount ?? 0)
            - SellTransactions.Sum(x => x.FiatAmountInDisplayCurrency?.Amount ?? 0),
            NonRemovedTransactions.FirstOrDefault()?.FiatAmountInDisplayCurrency?.FiatCurrency ?? FiatCurrency.UsDollar
        );

    public SyncResult<IManualTransactions> Sync(List<Transaction> newTransactions)
    {
        newTransactions = newTransactions
            .AsValueEnumerable()
            .Where(transaction => !AlreadyExists(transaction))
            .ToList();

        if (newTransactions.Count == 0)
        {
            return new SyncResult<IManualTransactions>(false, this);
        }

        var currentTransactions = Items
            .AppendMany(newTransactions)
            .ToHashSet();

        return new SyncResult<IManualTransactions>(true, new ManualTransactions(currentTransactions));
    }

    public IManualTransactions MarkAsRemoved(TransactionId transactionId)
    {
        var updatedTransactions = Items
            .AsValueEnumerable()
            .Select(x => x.Id == transactionId
                ? x with
                {
                    IsRemoved = true
                }
                : x)
            .ToHashSet();

        return new ManualTransactions(updatedTransactions);
    }

    public IManualTransactions MarkAsRemoved(IEnumerable<TransactionId> transactionIds)
    {
        var idsToRemove = transactionIds.ToHashSet();

        var updatedTransactions = Items
            .AsValueEnumerable()
            .Select(x => idsToRemove.Contains(x.Id)
                ? x with
                {
                    IsRemoved = true
                }
                : x)
            .ToHashSet();

        return new ManualTransactions(updatedTransactions);
    }

    public IManualTransactions Remove(IEnumerable<TransactionId> transactionIds)
    {
        var idsToRemove = transactionIds.ToHashSet();

        var updatedTransactions = Items
            .AsValueEnumerable()
            .Where(x => !idsToRemove.Contains(x.Id))
            .ToHashSet();

        return new ManualTransactions(updatedTransactions);
    }

    public async Task<PortfolioSummaryInfo> GetSummaryReportAsync(
        ICurrentBitcoinPriceProvider currentBitcoinPriceProvider,
        FiatCurrency displayCurrency,
        int taxExemptionMinimumHoldingPeriod,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(currentBitcoinPriceProvider);

        var activeTransactions = NonRemovedTransactions.ToList();

        if (activeTransactions.Count == 0)
            return PortfolioSummaryInfo.CreateEmpty(displayCurrency);

        var currentBtcPriceInDisplayCurrency = await currentBitcoinPriceProvider
            .GetCurrentBitcoinPriceAsync(displayCurrency, cancellationToken);

        return GetSummaryReport(currentBtcPriceInDisplayCurrency, displayCurrency, taxExemptionMinimumHoldingPeriod);
    }

    public PortfolioSummaryInfo GetSummaryReport(
        FiatAmount currentBtcPriceInDisplayCurrency,
        FiatCurrency displayCurrency,
        int taxExemptionMinimumHoldingPeriod
    )
    {
        if (!NonRemovedTransactions.Any())
            return PortfolioSummaryInfo.CreateEmpty(displayCurrency);

        var activeTransactions = NonRemovedTransactions.ToList();

        var netInvestedFiat = NetInvestedFiatAmountInDisplayCurrency;
        var netBitcoinAmount = NetBitcoinAmount;

        var currentValue = netBitcoinAmount.Amount * currentBtcPriceInDisplayCurrency;
        var netProfitLossFiat = currentValue - netInvestedFiat;
        var totalProfitLossPercentage = netInvestedFiat != 0
            ? Convert.ToDouble(netProfitLossFiat.Amount / netInvestedFiat.Amount * 100)
            : 0.0;

        var avgBtcPriceInUsd = new FiatAmount(activeTransactions.Average(x => x.MarketPriceInUsd), FiatCurrency.UsDollar);

        var taxFreeTransactions = taxExemptionMinimumHoldingPeriod == Portfolio.AlwaysTaxableHoldingPeriod
            ? new HashSet<Transaction>()
            : activeTransactions
                .Where(t => t.Timestamp <= DateTimeOffset.UtcNow.AddYears(-taxExemptionMinimumHoldingPeriod))
                .ToHashSet();

        var taxFreeTotalBtcInvestment = taxFreeTransactions.Sum(t => t.BtcAmount);

        var taxFreeFiatAmount = taxFreeTotalBtcInvestment * currentBtcPriceInDisplayCurrency;

        var fiatInvestedInMinimumHoldingPeriod = taxFreeTransactions.Sum(t => t.FiatAmountInDisplayCurrency!.Amount);

        var taxFreeFiatReturnOnInvestmentPercentage = fiatInvestedInMinimumHoldingPeriod != 0
            ? Convert.ToDouble(taxFreeFiatAmount.Amount / fiatInvestedInMinimumHoldingPeriod * 100)
            : 0.0;

        return new PortfolioSummaryInfo(
            netInvestedFiat,
            netBitcoinAmount,
            currentBtcPriceInDisplayCurrency,
            currentValue,
            netProfitLossFiat,
            totalProfitLossPercentage,
            avgBtcPriceInUsd,
            taxFreeFiatAmount,
            taxFreeFiatReturnOnInvestmentPercentage
        );
    }

    /// <summary>
    /// Re-values every active transaction in <paramref name="newDisplayCurrency"/> by fetching the
    /// Bitcoin price for the whole transaction period in one call. Removed transactions are kept as-is.
    /// </summary>
    public async Task<IManualTransactions> ChangeDisplayCurrencyAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        FiatCurrency newDisplayCurrency,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(historicalBitcoinPriceProvider);
        ArgumentNullException.ThrowIfNull(newDisplayCurrency);

        var activeTransactions = NonRemovedTransactions.ToList();

        if (activeTransactions.Count == 0)
            return this;

        var transactionDates = new List<DateOnly>(activeTransactions.Count);
        foreach (var transaction in activeTransactions)
        {
            transactionDates.Add(transaction.Timestamp.ToDate());
        }

        var historicalPrices = await historicalBitcoinPriceProvider.GetHistoricalPriceOfDateIntervalAsync(
            newDisplayCurrency,
            transactionDates.Min(),
            transactionDates.Max(),
            cancellationToken
        );

        var bitcoinPriceByDate = historicalPrices
            .ToDictionary(entry => entry.Key, entry => entry.Value.Price);

        var updatedTransactions = new List<Transaction>(Items.Count);
        var changed = false;

        foreach (var transaction in Items)
        {
            if (!transaction.IsRemoved
                && bitcoinPriceByDate.TryGetValue(transaction.Timestamp.ToDate(), out var price))
            {
                var revalued = transaction with
                {
                    FiatAmountInDisplayCurrency = new FiatAmount(
                        transaction.BtcAmount.Amount * price.Amount,
                        newDisplayCurrency
                    )
                };

                if (!revalued.Equals(transaction))
                    changed = true;

                updatedTransactions.Add(revalued);
                continue;
            }

            updatedTransactions.Add(transaction);
        }

        return changed ? new ManualTransactions(updatedTransactions) : this;
    }

    public bool AlreadyExists(Transaction newTransaction) =>
        Items.Any(x =>
            x.Timestamp == newTransaction.Timestamp
            && x.FiatAmountInUsd.Equals(newTransaction.FiatAmountInUsd)
            && x.BtcAmount.Amount == newTransaction.BtcAmount.Amount
            && x.Type == newTransaction.Type
            && x.TransactionSource.Equals(newTransaction.TransactionSource)
            && x.Note == newTransaction.Note
        );

    private static IList<Transaction> EnsureIsValid(IEnumerable<Transaction> transactions)
    {
        var items = transactions.ToList();

        EnsureNoDuplicates(items);
        EnsureAllHaveSamePortfolioId(items);
        EnsureAllTransactionsAreNormalizedInUsDollar(items);

        return items
            .OrderByDescending(x => x.Timestamp)
            .ToList();
    }

    private static void EnsureAllTransactionsAreNormalizedInUsDollar(List<Transaction> transactions)
    {
        foreach (var transaction in transactions)
        {
            if (!transaction.FiatAmountInUsd.IsInCurrency(FiatCurrency.UsDollar))
            {
                throw new ArgumentException(
                    $"All transactions must have FiatAmountInUsd in USD. Transaction {transaction.Id} has {transaction.FiatAmountInUsd.FiatCurrency}"
                );
            }
        }
    }

    private static void EnsureAllHaveSamePortfolioId(List<Transaction> transactions)
    {
        if (transactions.Count == 0)
        {
            return;
        }

        var portfolioId = transactions.First().PortfolioId;

        if (transactions.Any(transaction => transaction.PortfolioId != portfolioId))
        {
            throw new ArgumentException("All transactions must have the same PortfolioId");
        }
    }


    private static void EnsureNoDuplicates(List<Transaction> transactions)
    {
        var duplicates = transactions.Count - transactions.Distinct().Count();

        if (duplicates > 0)
        {
            throw new ArgumentException("Duplicate transactions found");
        }
    }
}