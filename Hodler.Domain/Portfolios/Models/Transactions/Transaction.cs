using Corz.Extensions.DateTime;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models.Transactions;

public record Transaction(
    PortfolioId PortfolioId,
    TransactionId Id,
    TransactionType Type,
    FiatAmount FiatAmount,
    BitcoinAmount BtcAmount,
    DateTimeOffset Timestamp,
    FiatAmount MarketPrice,
    ITransactionSource TransactionSource,
    BitcoinAmount? TransactionFee = null,
    bool IsRemoved = false
)
{
    public bool IsInCurrency(FiatCurrency fiatCurrency) => FiatAmount.FiatCurrency.Id == fiatCurrency.Id;

    public async static Task<Transaction> CreateAsync(
        PortfolioId portfolioId,
        TransactionType transactionType,
        FiatAmount fiatAmount,
        BitcoinAmount bitcoinAmount,
        DateTimeOffset timestamp,
        ITransactionSource transactionSource,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CancellationToken cancellationToken = default
    )
    {
        if (!fiatAmount.IsInCurrency(FiatCurrency.UsDollar))
        {
            fiatAmount = fiatAmount.ConvertTo(FiatCurrency.UsDollar);
        }

        var marketPriceOnTransactionDateInUsd = await historicalBitcoinPriceProvider
            .GetHistoricalPriceOnDateAsync(fiatAmount.FiatCurrency, timestamp.ToDate(), cancellationToken);

        return new Transaction(
            portfolioId,
            new TransactionId(Guid.NewGuid()),
            transactionType,
            fiatAmount,
            bitcoinAmount,
            timestamp,
            marketPriceOnTransactionDateInUsd.Price,
            transactionSource
        );
    }

    public async static Task<Transaction> CreateAsync(
        PortfolioId portfolioId,
        TransactionInfo transactionInfo,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CancellationToken cancellationToken
    )
    {
        return await CreateAsync(portfolioId,
            transactionInfo.Type,
            transactionInfo.FiatAmount,
            transactionInfo.BtcAmount,
            transactionInfo.Timestamp,
            transactionInfo.TransactionSource,
            historicalBitcoinPriceProvider,
            cancellationToken);
    }
}