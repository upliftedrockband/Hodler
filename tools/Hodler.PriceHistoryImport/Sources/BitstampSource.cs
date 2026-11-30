using System.Globalization;
using System.Text.Json;
using Hodler.Domain.Shared;

namespace Hodler.PriceHistoryImport.Sources;

/// <summary>
/// Bitstamp's public OHLC endpoint is keyless and returns daily closes, 1000 candles per request.
/// It is the primary USD/EUR source. Pages are requested backwards with <c>end</c> because a
/// <c>start</c> before the pair's first candle returns an empty page (BTC/EUR starts in 2013).
/// </summary>
internal sealed class BitstampSource(CachedHttpClient httpClient)
{
    private const long SecondsPerDay = 86_400;

    public async Task<IReadOnlyList<(DateOnly Date, decimal Close)>> GetDailyClosesAsync(
        string pair,
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken
    )
    {
        var result = new List<(DateOnly, decimal)>();
        var startEpoch = from.ToUnixTimeSeconds();
        var endEpoch = to.AddDays(1).ToUnixTimeSeconds();
        var end = endEpoch;

        while (end > startEpoch)
        {
            var url
                = $"https://www.bitstamp.net/api/v2/ohlc/{pair}/?step={SecondsPerDay}&limit=1000&end={end}";

            var body = await httpClient.GetStringAsync(url, cancellationToken);

            using var document = JsonDocument.Parse(body);

            if (!document.RootElement.TryGetProperty("data", out var data)
                || !data.TryGetProperty("ohlc", out var candles))
                throw new InvalidOperationException($"Bitstamp returned no OHLC data for {pair}.");

            if (candles.GetArrayLength() == 0)
                break;

            long oldestTimestamp = long.MaxValue;

            foreach (var candle in candles.EnumerateArray())
            {
                var timestamp = long.Parse(
                    candle.GetProperty("timestamp").GetString()!,
                    CultureInfo.InvariantCulture
                );

                oldestTimestamp = Math.Min(oldestTimestamp, timestamp);

                if (timestamp < startEpoch || timestamp >= endEpoch)
                    continue;

                var close = decimal.Parse(
                    candle.GetProperty("close").GetString()!,
                    CultureInfo.InvariantCulture
                );

                if (close <= 0)
                    continue;

                result.Add((
                    DateOnly.FromDateTime(DateTimeOffset.FromUnixTimeSeconds(timestamp).UtcDateTime),
                    close
                ));
            }

            if (oldestTimestamp <= startEpoch)
                break;

            end = oldestTimestamp - 1;
        }

        return result
            .GroupBy(entry => entry.Item1)
            .Select(group => group.Last())
            .ToList();
    }
}
