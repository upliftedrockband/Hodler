using Corz.Extensions.DateTime;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models.Transactions;

public record Transaction(
    PortfolioId PortfolioId,
    TransactionId Id,
    TransactionType Type,
    FiatAmount FiatAmountInUsd,
    BitcoinAmount BtcAmount,
    DateTimeOffset Timestamp,
    FiatAmount MarketPriceInUsd,
    ITransactionSource TransactionSource,
    FiatAmount FiatAmountInDisplayCurrency,
    BitcoinAmount? TransactionFee = null,
    string? Note = null,
    bool IsRemoved = false
)
{
    public async static Task<Transaction> CreateAsync(
        PortfolioId portfolioId,
        TransactionType transactionType,
        FiatAmount fiatAmount,
        BitcoinAmount bitcoinAmount,
        DateTimeOffset timestamp,
        ITransactionSource transactionSource,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        FiatCurrency displayCurrency,
        CancellationToken cancellationToken = default,
        string? note = null
    )
    {
        var date = timestamp.ToDate();

        IBitcoinPrice? marketPriceOnTransactionDateInDisplayCurrency = null;
        if (!fiatAmount.IsInCurrency(displayCurrency))
        {
            marketPriceOnTransactionDateInDisplayCurrency = await historicalBitcoinPriceProvider
                .GetHistoricalPriceOnDateAsync(displayCurrency, date, cancellationToken);
        }

        var marketPriceOnTransactionDateInUsd = await historicalBitcoinPriceProvider
            .GetHistoricalPriceOnDateAsync(FiatCurrency.UsDollar, date, cancellationToken);

        return Create(
            portfolioId,
            transactionType,
            fiatAmount,
            bitcoinAmount,
            timestamp,
            transactionSource,
            displayCurrency,
            marketPriceOnTransactionDateInDisplayCurrency,
            marketPriceOnTransactionDateInUsd,
            note
        );
    }

    /// <summary>
    /// Creates a transaction from prices that were loaded once for a whole batch,
    /// so importing thousands of exchange trades does not issue one provider
    /// lookup per transaction.
    /// </summary>
    public static Transaction Create(
        PortfolioId portfolioId,
        TransactionInfo transactionInfo,
        HistoricalBitcoinPrices historicalBitcoinPrices,
        FiatCurrency displayCurrency
    )
    {
        ArgumentNullException.ThrowIfNull(transactionInfo);
        ArgumentNullException.ThrowIfNull(historicalBitcoinPrices);
        ArgumentNullException.ThrowIfNull(displayCurrency);

        var date = transactionInfo.Timestamp.ToDate();

        var marketPriceOnTransactionDateInDisplayCurrency = transactionInfo.FiatAmount.IsInCurrency(displayCurrency)
            ? null
            : historicalBitcoinPrices.PriceOn(displayCurrency, date);

        var marketPriceOnTransactionDateInUsd = historicalBitcoinPrices.PriceOn(FiatCurrency.UsDollar, date);

        return Create(
            portfolioId,
            transactionInfo.Type,
            transactionInfo.FiatAmount,
            transactionInfo.BtcAmount,
            transactionInfo.Timestamp,
            transactionInfo.TransactionSource,
            displayCurrency,
            marketPriceOnTransactionDateInDisplayCurrency,
            marketPriceOnTransactionDateInUsd,
            transactionInfo.Notes
        );
    }

    private static Transaction Create(
        PortfolioId portfolioId,
        TransactionType transactionType,
        FiatAmount fiatAmount,
        BitcoinAmount bitcoinAmount,
        DateTimeOffset timestamp,
        ITransactionSource transactionSource,
        FiatCurrency displayCurrency,
        IBitcoinPrice? marketPriceOnTransactionDateInDisplayCurrency,
        IBitcoinPrice marketPriceOnTransactionDateInUsd,
        string? note
    )
    {
        var fiatAmountInDisplayCurrency = fiatAmount;
        var fiatAmountInUsDollar = fiatAmount;

        if (!fiatAmountInDisplayCurrency.IsInCurrency(displayCurrency))
        {
            if (marketPriceOnTransactionDateInDisplayCurrency is null)
            {
                throw new InvalidOperationException(
                    $"The historical {displayCurrency.Ticker} price was not loaded for this transaction."
                );
            }

            fiatAmountInDisplayCurrency = new FiatAmount(
                bitcoinAmount * marketPriceOnTransactionDateInDisplayCurrency.Price,
                displayCurrency
            );
        }

        if (!fiatAmountInUsDollar.IsInCurrency(FiatCurrency.UsDollar))
        {
            fiatAmountInUsDollar = new FiatAmount(
                bitcoinAmount * marketPriceOnTransactionDateInUsd.Price,
                FiatCurrency.UsDollar
            );
        }

        return new Transaction(
            portfolioId,
            new TransactionId(Guid.NewGuid()),
            transactionType,
            fiatAmountInUsDollar,
            bitcoinAmount,
            timestamp,
            marketPriceOnTransactionDateInUsd.Price,
            transactionSource,
            fiatAmountInDisplayCurrency,
            Note: note
        );
    }

    public async static Task<Transaction> CreateAsync(
        PortfolioId portfolioId,
        TransactionInfo transactionInfo,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        FiatCurrency displayCurrency,
        CancellationToken cancellationToken = default
    )
    {
        return await CreateAsync(portfolioId,
            transactionInfo.Type,
            transactionInfo.FiatAmount,
            transactionInfo.BtcAmount,
            transactionInfo.Timestamp,
            transactionInfo.TransactionSource,
            historicalBitcoinPriceProvider,
            displayCurrency,
            cancellationToken,
            note: transactionInfo.Notes
        );
    }

    /// <summary>
    /// Restores a transaction from a backup, preserving the original Id and market price
    /// without fetching data from an external price provider.
    /// </summary>
    public static Transaction Restore(
        PortfolioId portfolioId,
        TransactionId id,
        TransactionType type,
        FiatAmount fiatAmountInUsd,
        BitcoinAmount btcAmount,
        DateTimeOffset timestamp,
        FiatAmount marketPriceInUsd,
        ITransactionSource transactionSource,
        string? note = null
    )
    {
        return new Transaction(
            portfolioId,
            id,
            type,
            fiatAmountInUsd,
            btcAmount,
            timestamp,
            marketPriceInUsd,
            transactionSource,
            fiatAmountInUsd, // backup values are USD-denominated; display currency defaults to USD
            Note: note
        );
    }
}