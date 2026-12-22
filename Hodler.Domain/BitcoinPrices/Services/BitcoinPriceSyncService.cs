using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.Internal;
using Microsoft.Extensions.Logging;
using ZLinq;

namespace Hodler.Domain.BitcoinPrices.Services;

public class BitcoinPriceSyncService(
    IHistoricalBitcoinPriceApiClient historicalBitcoinPriceApiClient,
    ICurrentBitcoinPriceProvider currentBitcoinPriceProvider,
    IBitcoinPriceRepository bitcoinPriceRepository,
    ISystemClock systemClock,
    ILogger<BitcoinPriceSyncService> logger
) : IBitcoinPriceSyncService
{
    /// <summary>
    /// Fetches the prices that are missing from the repository. Today's candle is not requested
    /// from the historical API: it is still open, changes until the day ends and costs a request
    /// every day. The current spot price is used instead, which keeps the daily quota for the
    /// closed candles.
    /// </summary>
    public async Task<IReadOnlyCollection<IBitcoinPrice>> SyncMissingPricesAsync(
        FiatCurrency fiatCurrency,
        DateOnly startDate,
        DateOnly endDate,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(fiatCurrency);

        if (startDate > endDate)
            return [];

        var today = DateOnly.FromDateTime(systemClock.UtcNow.UtcDateTime);
        var prices = new List<IBitcoinPrice>();

        var historicalEndDate = endDate < today ? endDate : today.AddDays(-1);

        if (startDate <= historicalEndDate)
        {
            var historicalPrices = await historicalBitcoinPriceApiClient.GetHistoricalDailyBitcoinPricesAsync(
                fiatCurrency,
                startDate,
                historicalEndDate,
                cancellationToken
            );

            prices.AddRange(historicalPrices);
        }

        if (startDate <= today && today <= endDate)
            await AddCurrentPriceAsync(fiatCurrency, today, prices, cancellationToken);

        var distinctPrices = prices.AsValueEnumerable().Distinct().ToList();

        if (distinctPrices.Count > 0)
            await bitcoinPriceRepository.StoreAsync(distinctPrices, cancellationToken);

        return distinctPrices;
    }

    private async Task AddCurrentPriceAsync(
        FiatCurrency fiatCurrency,
        DateOnly today,
        List<IBitcoinPrice> prices,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var currentPrice = await currentBitcoinPriceProvider.GetCurrentBitcoinPriceAsync(
                fiatCurrency,
                cancellationToken
            );

            if (currentPrice.Amount <= 0)
                return;

            prices.Add(new BitcoinPrice(today, fiatCurrency, currentPrice));
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception exception)
        {
            // The historical prices are still useful; today's point is filled on the next call.
            logger.LogWarning(
                "Could not resolve the current bitcoin price in {Currency}; today's price stays unfilled ({ExceptionType})",
                fiatCurrency.Ticker,
                exception.GetType().Name
            );
        }
    }
}
