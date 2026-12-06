using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.Repositories.BitcoinPrices.Seed;
using Hodler.PriceHistoryImport.Sources;

namespace Hodler.PriceHistoryImport;

/// <summary>
/// Extends an existing seed with the days that were published after the last run. This is the
/// command used by the release workflow: a release only has to fetch the recent gap instead of
/// rebuilding sixteen years of history, and the embedded seed always reaches the release date.
/// The gap is built with the same Bitstamp/ECB sources as a full build (CoinGecko only fills
/// days the primary sources missed), so it does not depend on CoinGecko's one-year free window.
/// </summary>
internal static class RefreshCommand
{
    public static async Task<int> RunAsync(CommandOptions options, CancellationToken cancellationToken)
    {
        var output = options.Get("output") ?? "bitcoin-prices.csv.gz";
        var fullPath = Path.GetFullPath(output);

        if (!File.Exists(fullPath))
            throw new FileNotFoundException(
                $"The seed '{fullPath}' does not exist. Run the build command first.",
                fullPath
            );

        var to = options.GetDate("to") ?? DateOnly.FromDateTime(DateTime.UtcNow.AddDays(-1));

        List<BitcoinPriceSeedPoint> existing;

        await using (var file = File.OpenRead(fullPath))
            existing = (await BitcoinPriceCsv.ReadCompressedAsync(file, cancellationToken)).ToList();

        if (existing.Count == 0)
            throw new InvalidOperationException(
                $"The seed '{fullPath}' is empty. Run the build command first."
            );

        // Continue after the newest stored day across all currencies. Every currency is written by
        // the same builder pass, so the seed stays aligned and the refresh is a single gap.
        var lastDate = existing.Max(point => point.Date);
        var requestedFrom = options.GetDate("from");
        var from = requestedFrom is { } requested && requested > lastDate
            ? requested
            : lastDate.AddDays(1);

        if (from > to)
        {
            Console.WriteLine(
                $"The seed is already complete through {lastDate:yyyy-MM-dd}; nothing to do."
            );

            return 0;
        }

        using var httpClient = new CachedHttpClient(
            options.Get("cache-dir")
            ?? Path.Combine(Directory.GetCurrentDirectory(), ".price-cache"),
            !options.IsTrue("no-cache")
        );

        var builder = new PriceSeriesBuilder(
            new BlockchainInfoSource(httpClient),
            new BitstampSource(httpClient),
            new EcbFxSource(httpClient),
            new CoinGeckoSource(httpClient)
        );

        var result = await builder.BuildAsync(
            from,
            to,
            options.IsTrue("eur-from-usd"),
            cancellationToken
        );

        var merged = existing.ToDictionary(
            point => (point.Currency, point.Date),
            point => point
        );

        var refreshed = 0;

        foreach (var point in result.Points)
        {
            if (point.Date < from || point.Date > to || point.Close <= 0)
                continue;

            merged[(point.Currency, point.Date)] = point;
            refreshed++;
        }

        var points = merged.Values
            .OrderBy(point => FiatCurrency.GetById(point.Currency).Ticker, StringComparer.Ordinal)
            .ThenBy(point => point.Date)
            .ToList();

        var fromDate = points.Min(point => point.Date);
        var toDate = points.Max(point => point.Date);
        var counts = points
            .GroupBy(point => FiatCurrency.GetById(point.Currency).Ticker)
            .ToDictionary(group => group.Key, group => group.Count());

        await SeedFile.WriteAsync(
            output,
            points,
            new SeedMetadata(
                DateTimeOffset.UtcNow,
                fromDate.ToString("yyyy-MM-dd"),
                toDate.ToString("yyyy-MM-dd"),
                PriceSeriesBuilder.Floor.ToString("yyyy-MM-dd"),
                result.UsdSource,
                result.EurSource,
                result.OtherCurrenciesSource,
                result.RecentFallback,
                points.Count,
                counts
            ),
            cancellationToken
        );

        Console.WriteLine(
            refreshed > 0
                ? $"Refreshed {refreshed} rows ({from:yyyy-MM-dd}..{to:yyyy-MM-dd}); the seed now ends at {toDate:yyyy-MM-dd}."
                : $"No new rows were produced for {from:yyyy-MM-dd}..{to:yyyy-MM-dd}; the seed still ends at {toDate:yyyy-MM-dd}."
        );

        return 0;
    }
}
