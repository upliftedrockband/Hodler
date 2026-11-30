using Hodler.Integration.Repositories.BitcoinPrices.Seed;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.PriceHistoryImport;

internal static class SeedDatabaseCommand
{
    /// <summary>
    /// Applies the seed embedded in <c>Hodler.Integration.Repositories</c> to a database without
    /// starting the API. Useful to validate a freshly generated seed before releasing it.
    /// </summary>
    public static async Task<int> RunAsync(
        CommandOptions options,
        CancellationToken cancellationToken
    )
    {
        var connectionString = PriceHistoryRange.RequireConnectionString(options);

        await using var dbContext = PriceHistoryRange.CreateDbContext(connectionString);

        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(
                new Dictionary<string, string?>
                {
                    ["Bitcoin:PricesSeed:Enabled"] = "true"
                }
            )
            .Build();

        var importer = new BitcoinPriceSeedImporter(
            dbContext,
            configuration,
            NullLogger<BitcoinPriceSeedImporter>.Instance
        );

        var inserted = await importer.ImportAsync(cancellationToken);

        Console.WriteLine($"Seed import finished: {inserted} rows inserted.");

        return 0;
    }
}
