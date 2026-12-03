using System.Text.Json;

namespace Hodler.PriceHistoryImport.Sources;

/// <summary>
/// blockchain.info's public chart API. It publishes the average USD market price per day since
/// 2010-07-17, which is the only free source for the first year of trading.
/// </summary>
internal sealed class BlockchainInfoSource(CachedHttpClient httpClient)
{
    private const string Url
        = "https://api.blockchain.info/charts/market-price?timespan=all&format=json&sampled=false";

    public async Task<IReadOnlyList<(DateOnly Date, decimal Close)>> GetDailyAverageAsync(
        CancellationToken cancellationToken
    )
    {
        var body = await httpClient.GetStringAsync(Url, cancellationToken);

        using var document = JsonDocument.Parse(body);

        if (!document.RootElement.TryGetProperty("values", out var values))
            throw new InvalidOperationException("blockchain.info returned no 'values' array.");

        var result = new List<(DateOnly, decimal)>();

        foreach (var value in values.EnumerateArray())
        {
            var timestamp = value.GetProperty("x").GetInt64();
            var price = (decimal)value.GetProperty("y").GetDouble();

            // The chart starts in 2009 with zeroes because there was no market yet.
            if (price <= 0)
                continue;

            var date = DateOnly.FromDateTime(
                DateTimeOffset.FromUnixTimeSeconds(timestamp).UtcDateTime
            );

            result.Add((date, price));
        }

        return result;
    }
}
