using System.Collections.ObjectModel;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models.Transactions;

public class ManualTransactions : ReadOnlyCollection<Transaction>, IManualTransactions
{
    public IEnumerable<Transaction> NonRemovedTransactions => Items.Where(x => !x.IsRemoved);

    public IManualTransactions BuyTransactions => new ManualTransactions(NonRemovedTransactions.Where(x => x.Type == TransactionType.Buy));
    public IManualTransactions SellTransactions => new ManualTransactions(NonRemovedTransactions.Where(x => x.Type == TransactionType.Sell));

    public BitcoinAmount NetBitcoinAmount =>
        BuyTransactions.Sum(x => x.BtcAmount)
        - SellTransactions.Sum(x => x.BtcAmount);


    public ManualTransactions(IEnumerable<Transaction> transactions)
        : base(EnsureIsValid(transactions))
    {
    }

    public SyncResult<IManualTransactions> Sync(List<Transaction> newTransactions)
    {
        var changed = false;
        newTransactions = newTransactions
            .OrderBy(x => x.Timestamp)
            .Where(transaction => !AlreadyExists(transaction))
            .ToList();

        var currentTransactions = Items
            .OrderBy(x => x.Timestamp)
            .ToList();

        foreach (var transaction in newTransactions)
        {
            currentTransactions.Add(transaction);
            changed = true;
        }

        return new SyncResult<IManualTransactions>(changed, changed ? new ManualTransactions(currentTransactions) : this);
    }

    public IManualTransactions Remove(TransactionId transactionId)
    {
        var updatedTransactions = Items.Select(x => 
            x.Id == transactionId ? x with { IsRemoved = true } : x
        );
        return new ManualTransactions(updatedTransactions);
    }

    public IManualTransactions Remove(IEnumerable<TransactionId> transactionIds)
    {
        var idsToRemove = transactionIds.ToHashSet();
        var updatedTransactions = Items.Select(x => 
            idsToRemove.Contains(x.Id) ? x with { IsRemoved = true } : x
        );
        return new ManualTransactions(updatedTransactions);
    }

    public async Task<PortfolioSummaryInfo> GetSummaryReportAsync(
        ICurrentBitcoinPriceProvider currentBitcoinPriceProvider,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(currentBitcoinPriceProvider);

        var activeTransactions = NonRemovedTransactions.ToList();

        if (activeTransactions.Count == 0)
            return PortfolioSummaryInfo.Empty;

        var currentBtcPriceInUsd = await currentBitcoinPriceProvider
            .GetCurrentBitcoinPriceInAmericanDollarsAsync(cancellationToken);

        var transactions = activeTransactions
            .Select(x => x.IsInCurrency(FiatCurrency.UsDollar)
                ? x
                : x with { FiatAmount = x.FiatAmount.ConvertTo(FiatCurrency.UsDollar) }
            )
            .ToList();

        var netInvestedFiat = BuyTransactions.Sum(x => x.FiatAmount.Amount)
                              - SellTransactions.Sum(x => x.FiatAmount.Amount);

        var currentValue = NetBitcoinAmount * currentBtcPriceInUsd.Amount;
        var totalProfitFiat = currentValue - netInvestedFiat;
        var totalProfitPercentage = netInvestedFiat > 0
            ? Convert.ToDouble(totalProfitFiat / netInvestedFiat * 100)
            : 0.0;

        // todo: either all in usd or convert to user currency
        var avgBtcPrice = transactions.Average(x => x.MarketPrice);

        // todo: this is only true for germany, fix this for other countries
        var taxFreeTotalBtcInvestment = transactions
            .Where(t => t.Timestamp <= DateTimeOffset.UtcNow.AddYears(-1))
            .Sum(t => t.BtcAmount);

        var taxFreeProfit = taxFreeTotalBtcInvestment * currentBtcPriceInUsd.Amount;

        // todo: replace with user currency
        var fiatCurrency = transactions.First().FiatAmount.FiatCurrency;

        return new PortfolioSummaryInfo(
            new FiatAmount(netInvestedFiat, fiatCurrency),
            NetBitcoinAmount,
            currentBtcPriceInUsd,
            new FiatAmount(currentValue, fiatCurrency),
            new FiatAmount(totalProfitFiat, fiatCurrency),
            totalProfitPercentage,
            new FiatAmount(avgBtcPrice, fiatCurrency),
            new FiatAmount(taxFreeProfit, fiatCurrency),
            Convert.ToDouble(taxFreeTotalBtcInvestment)
        );
    }

    public bool AlreadyExists(Transaction newTransaction) =>
        NonRemovedTransactions.Any(x => 
                       x.Timestamp == newTransaction.Timestamp
                       && x.FiatAmount.Equals(newTransaction.FiatAmount)
                       && x.BtcAmount.Amount == newTransaction.BtcAmount.Amount
                       && x.Type == newTransaction.Type
                       && x.TransactionSource.Equals(newTransaction.TransactionSource)
        );

    private static IList<Transaction> EnsureIsValid(IEnumerable<Transaction> transactions)
    {
        var items = transactions.ToList();

        EnsureNoDuplicates(items);
        EnsureAllHaveSamePortfolioId(items);

        return items
            .OrderByDescending(x => x.Timestamp)
            .ToList();
    }

    private static void EnsureAllHaveSamePortfolioId(List<Transaction> transactions)
    {

        if (transactions.Count == 0)
            return;

        var portfolioId = transactions.First().PortfolioId;

        if (transactions.Any(transaction => transaction.PortfolioId != portfolioId))
            throw new ArgumentException("All transactions must have the same PortfolioId");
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