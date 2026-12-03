using System.Text.Json;
using Hodler.Domain.Shared;

namespace Hodler.PriceHistoryImport.Sources;

/// <summary>
/// CoinGecko's public market chart endpoint. The free plan can serve roughly the last 365 days,
/// so it is used to fill the most recent gaps (and as a cross-check), never as the main history.
/// </summary>
internal sealed class CoinGeckoSource(CachedHttpClient httpClient)
{
    public static readonly DateOnly FreePlanWindowStart =
        DateOnly.FromDateTime(DateTime.UtcNow.AddDays(-365));

    public async Task<IReadOnlyList<(DateOnly Date, decimal Close)>> GetDailyClosesAsync(
        string currencyTicker,
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken
    )
    {
        var fromUnix = from.ToUnixTimeSeconds();
        var toUnix = to.AddDays(1).ToUnixTimeSeconds();

        var url
            = "https://api.coingecko.com/api/v3/coins/bitcoin/market_chart/range"
              + $"?vs_currency={currencyTicker.ToLowerInvariant()}&from={fromUnix}&to={toUnix}";

        var body = await httpClient.GetStringAsync(url, cancellationToken);

        using var document = JsonDocument.Parse(body);

        if (!document.RootElement.TryGetProperty("prices", out var prices))
            throw new InvalidOperationException(
                $"CoinGecko returned no prices for {currencyTicker}: {body[..Math.Min(200, body.Length)]}"
            );

        // The endpoint returns samples (hourly for short ranges); the last sample of a UTC day is
        // its close, which matches the daily candles of the other sources.
        var byDate = new SortedDictionary<DateOnly, decimal>();

        foreach (var price in prices.EnumerateArray())
        {
            if (price.GetArrayLength() < 2)
                continue;

            var timestamp = price[0].GetInt64();
            var close = (decimal)price[1].GetDouble();

            if (close <= 0)
                continue;

            var date = DateOnly.FromDateTime(
                DateTimeOffset.FromUnixTimeMilliseconds(timestamp).UtcDateTime
            );

            if (date < from || date > to)
                continue;

            byDate[date] = close;
        }

        return byDate.Select(entry => (entry.Key, entry.Value)).ToList();
    }
}
