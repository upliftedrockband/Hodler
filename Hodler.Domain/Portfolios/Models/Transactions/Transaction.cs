using Corz.Extensions.DateTime;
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
        var fiatAmountInDisplayCurrency = fiatAmount;
        var fiatAmountInUsDollar = fiatAmount;

        if (!fiatAmountInDisplayCurrency.IsInCurrency(displayCurrency))
        {
            var marketPriceOnTransactionDateInDisplayCurrency = await historicalBitcoinPriceProvider
                .GetHistoricalPriceOnDateAsync(displayCurrency, timestamp.ToDate(), cancellationToken);

            fiatAmountInDisplayCurrency = new FiatAmount(
                bitcoinAmount * marketPriceOnTransactionDateInDisplayCurrency.Price,
                displayCurrency
            );
        }

        var marketPriceOnTransactionDateInUsd = await historicalBitcoinPriceProvider
            .GetHistoricalPriceOnDateAsync(FiatCurrency.UsDollar, timestamp.ToDate(), cancellationToken);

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