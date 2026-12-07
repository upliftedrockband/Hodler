using Hodler.Integration.Repositories.BitcoinPrices.Seed;
using Microsoft.EntityFrameworkCore;

namespace Hodler.PriceHistoryImport;

internal static class DatabaseCommands
{
    public static async Task<int> ImportAsync(
        CommandOptions options,
        PriceSeriesBuilder builder,
        CancellationToken cancellationToken
    )
    {
        var connectionString = PriceHistoryRange.RequireConnectionString(options);
        var (from, to) = PriceHistoryRange.Resolve(options);
        var dryRun = options.IsTrue("dry-run");
        var eurFromUsd = options.IsTrue("eur-from-usd");

        var result = await builder.BuildAsync(from, to, eurFromUsd, cancellationToken);

        await using var dbContext = PriceHistoryRange.CreateDbContext(connectionString);

        var existingDates = new Dictionary<int, HashSet<DateOnly>>();

        foreach (var currencyId in result.Points.Select(point => point.Currency).Distinct())
        {
            var dates = await dbContext
                .BitcoinPrices
                .Where(price =>
                    price.Currency == currencyId && price.Date >= from && price.Date <= to
                )
                .Select(price => price.Date)
                .ToListAsync(cancellationToken);

            existingDates[currencyId] = dates.ToHashSet();
        }

        var missing = result
            .Points
            .Where(point => !existingDates[point.Currency].Contains(point.Date))
            .ToList();

        Console.WriteLine();
        Console.WriteLine("Currency | built | already stored | missing");

        foreach (var group in result.Points.GroupBy(point => point.Currency).OrderBy(group => PriceHistoryRange.Ticker(group.Key), StringComparer.Ordinal))
        {
            var alreadyStored = group.Count(point => existingDates[group.Key].Contains(point.Date));

            Console.WriteLine(
                $"{PriceHistoryRange.Ticker(group.Key),-8} | {group.Count(),5} | {alreadyStored,14} | {group.Count() - alreadyStored,7}"
            );
        }

        if (dryRun)
        {
            Console.WriteLine($"Dry run: {missing.Count} rows would be inserted.");
            return 0;
        }

        var inserted = await BitcoinPriceBulkWriter.InsertMissingAsync(dbContext, missing, cancellationToken);

        Console.WriteLine($"Inserted {inserted} rows, {missing.Count - inserted} skipped by the conflict rule.");
        return 0;
    }

    public static async Task<int> ExportAsync(
        CommandOptions options,
        CancellationToken cancellationToken
    )
    {
        var connectionString = PriceHistoryRange.RequireConnectionString(options);
        var (from, to) = PriceHistoryRange.Resolve(options);
        var output = options.Get("output")
                     ?? throw new ArgumentException("Provide --output <path.csv.gz> for the seed file.");

        await using var dbContext = PriceHistoryRange.CreateDbContext(connectionString);

        var rows = await dbContext
            .BitcoinPrices
            .Where(price => price.Date >= from && price.Date <= to)
            .Select(price => new { price.Date, price.Currency, price.Close })
            .ToListAsync(cancellationToken);

        var points = rows
            .Select(row => new BitcoinPriceSeedPoint(row.Date, row.Currency, row.Close))
            .OrderBy(point => PriceHistoryRange.Ticker(point.Currency), StringComparer.Ordinal)
            .ThenBy(point => point.Date)
            .ToList();

        var counts = points
            .GroupBy(point => PriceHistoryRange.Ticker(point.Currency))
            .ToDictionary(group => group.Key, group => group.Count());

        await SeedFile.WriteAsync(
            output,
            points,
            new SeedMetadata(
                DateTimeOffset.UtcNow,
                from.ToString("yyyy-MM-dd"),
                to.ToString("yyyy-MM-dd"),
                PriceSeriesBuilder.Floor.ToString("yyyy-MM-dd"),
                "Exported from the database, including values synchronized from CoinGecko",
                "n/a",
                "n/a",
                "n/a",
                points.Count,
                counts
            ),
            cancellationToken
        );

        return 0;
    }

    public static async Task<int> VerifyAsync(
        CommandOptions options,
        CancellationToken cancellationToken
    )
    {
        var connectionString = PriceHistoryRange.RequireConnectionString(options);
        var (from, to) = PriceHistoryRange.Resolve(options);

        await using var dbContext = PriceHistoryRange.CreateDbContext(connectionString);

        var rows = await dbContext
            .BitcoinPrices
            .Where(price => price.Date >= from && price.Date <= to)
            .Select(price => new { price.Currency, price.Date, price.Close })
            .ToListAsync(cancellationToken);

        Console.WriteLine($"BitcoinPrices coverage {from:yyyy-MM-dd}..{to:yyyy-MM-dd}");
        Console.WriteLine("Currency | rows | first      | last       | missing days | invalid");

        var hasGaps = false;

        foreach (var group in rows.GroupBy(row => row.Currency).OrderBy(group => PriceHistoryRange.Ticker(group.Key), StringComparer.Ordinal))
        {
            var dates = group.Select(row => row.Date).ToHashSet();
            var first = dates.Min();
            var last = dates.Max();
            var expected = last.DayNumber - first.DayNumber + 1;
            var missing = expected - dates.Count;
            var invalid = group.Count(row => row.Close <= 0);

            hasGaps |= missing > 0 || invalid > 0;

            Console.WriteLine(
                $"{PriceHistoryRange.Ticker(group.Key),-8} | {dates.Count,4} | {first:yyyy-MM-dd} | {last:yyyy-MM-dd} | {missing,12} | {invalid,7}"
            );
        }

        if (rows.Count == 0)
        {
            Console.WriteLine("No price rows found.");
            return 1;
        }

        return hasGaps ? 1 : 0;
    }
}
