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
        // Resyncing an already imported exchange used to scan every stored
        // transaction for every incoming one (O(n²)), which made a no-op resync of
        // a large ledger slower than the first import. Match on the same fields as
        // AlreadyExists, but hash the stored transactions once.
        var knownTransactions = Items.ToHashSet(TransactionIdentityComparer.Instance);

        newTransactions = newTransactions
            .AsValueEnumerable()
            .Where(knownTransactions.Add)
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

        // The live price is reported even before the first transaction: a new account still
        // shows today's bitcoin price on the dashboard and insights.
        var currentBtcPriceInDisplayCurrency = await currentBitcoinPriceProvider
            .GetCurrentBitcoinPriceAsync(displayCurrency, cancellationToken);

        if (!NonRemovedTransactions.Any())
            return PortfolioSummaryInfo.CreateEmpty(displayCurrency, currentBtcPriceInDisplayCurrency);

        return GetSummaryReport(currentBtcPriceInDisplayCurrency, displayCurrency, taxExemptionMinimumHoldingPeriod);
    }

    public PortfolioSummaryInfo GetSummaryReport(
        FiatAmount currentBtcPriceInDisplayCurrency,
        FiatCurrency displayCurrency,
        int taxExemptionMinimumHoldingPeriod
    )
    {
        if (!NonRemovedTransactions.Any())
            return PortfolioSummaryInfo.CreateEmpty(displayCurrency, currentBtcPriceInDisplayCurrency);

        var activeTransactions = NonRemovedTransactions.ToList();

        var netInvestedFiat = NetInvestedFiatAmountInDisplayCurrency;
        var netBitcoinAmount = NetBitcoinAmount;

        var currentValue = netBitcoinAmount.Amount * currentBtcPriceInDisplayCurrency;
        var netProfitLossFiat = currentValue - netInvestedFiat;
        var totalProfitLossPercentage = netInvestedFiat.Amount != 0
            ? Convert.ToDouble(netProfitLossFiat.Amount / netInvestedFiat.Amount * 100)
            : 0.0;

        // The average cost is the break-even price of the BTC still held: net invested
        // divided by net BTC, in the display currency. It has to agree with the signed
        // P/L, so sells (already netted out of NetInvested) affect it. A plain mean of
        // the market price on each transaction date is not a cost basis: it ignores
        // position size, includes sells, and uses the stored market price rather than
        // the amount actually paid.
        var signedNetBitcoin = activeTransactions.Sum(t => t.Type switch
        {
            TransactionType.Buy => t.BtcAmount.Amount,
            TransactionType.Sell => -t.BtcAmount.Amount,
            _ => 0m
        });

        var averageCost = signedNetBitcoin > 0
            ? new FiatAmount(netInvestedFiat.Amount / signedNetBitcoin, displayCurrency)
            : FiatAmount.Zero(displayCurrency);

        var taxFreeTransactions = taxExemptionMinimumHoldingPeriod == Portfolio.AlwaysTaxableHoldingPeriod
            ? []
            : activeTransactions
                .Where(t =>
                    t.Type == TransactionType.Buy
                    && t.Timestamp <= DateTimeOffset.UtcNow.AddYears(-taxExemptionMinimumHoldingPeriod)
                )
                .ToList();

        // Only the BTC that is still held can be tax-free. Sells consume the oldest lots first,
        // so subtract every sell from the eligible buys and cap the result at current holdings.
        var eligibleBuyBitcoin = taxFreeTransactions.Sum(t => t.BtcAmount.Amount);
        var totalSoldBitcoin = activeTransactions
            .Where(t => t.Type == TransactionType.Sell)
            .Sum(t => t.BtcAmount.Amount);
        var taxFreeBitcoin = Math.Min(
            Math.Max(eligibleBuyBitcoin - totalSoldBitcoin, 0),
            Math.Max(netBitcoinAmount.Amount, 0)
        );

        // The tax-free amount is the fiat the user could cash out today by selling the eligible
        // BTC. It is a value, not a gain, so it can never exceed the current portfolio value.
        var taxFreeFiatAmount = taxFreeBitcoin * currentBtcPriceInDisplayCurrency;
        var taxFreeFiatAmountPercentage = currentValue.Amount != 0
            ? Convert.ToDouble(taxFreeFiatAmount.Amount / currentValue.Amount * 100)
            : 0.0;

        return new PortfolioSummaryInfo(
            netInvestedFiat,
            netBitcoinAmount,
            currentBtcPriceInDisplayCurrency,
            currentValue,
            netProfitLossFiat,
            totalProfitLossPercentage,
            averageCost,
            taxFreeFiatAmount,
            taxFreeFiatAmountPercentage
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

    /// <summary>
    /// Value equality over the fields <see cref="AlreadyExists"/> compares. Used to
    /// turn the repeated linear scans in <see cref="Sync"/> into a set lookup.
    /// </summary>
    private sealed class TransactionIdentityComparer : IEqualityComparer<Transaction>
    {
        public static readonly TransactionIdentityComparer Instance = new();

        public bool Equals(Transaction? x, Transaction? y) =>
            ReferenceEquals(x, y)
            || (
                x is not null
                && y is not null
                && x.Timestamp == y.Timestamp
                && x.FiatAmountInUsd.Equals(y.FiatAmountInUsd)
                && x.BtcAmount.Amount == y.BtcAmount.Amount
                && x.Type == y.Type
                && x.TransactionSource.Equals(y.TransactionSource)
                && x.Note == y.Note
            );

        public int GetHashCode(Transaction transaction) =>
            HashCode.Combine(
                transaction.Timestamp,
                transaction.FiatAmountInUsd,
                transaction.BtcAmount.Amount,
                transaction.Type,
                transaction.TransactionSource,
                transaction.Note
            );
    }
}
