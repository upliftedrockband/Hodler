using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.BitcoinPrices.Ports;

/// <summary>
/// A daily-candle source for historical bitcoin prices. The sync service depends on this
/// provider-neutral port so the keyless CoinGecko client can be swapped for another source
/// without touching the application layer.
/// </summary>
public interface IHistoricalBitcoinPriceApiClient
{
    Task<IReadOnlyCollection<IBitcoinPrice>> GetHistoricalDailyBitcoinPricesAsync(
        FiatCurrency fiatCurrency,
        DateOnly startDate,
        DateOnly endDate,
        CancellationToken cancellationToken = default
    );
}
