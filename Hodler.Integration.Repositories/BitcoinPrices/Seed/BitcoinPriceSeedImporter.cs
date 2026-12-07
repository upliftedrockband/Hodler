using System.Diagnostics;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.Repositories.BitcoinPrices.Context;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.Repositories.BitcoinPrices.Seed;

/// <summary>
/// Imports the daily closes that are embedded in this assembly. The seed makes a fresh install
/// useful without waiting on an external provider and fills the history of every supported display
/// currency in one shot. It is additive only: rows that already exist (synced by the running app)
/// are never overwritten.
/// </summary>
public sealed class BitcoinPriceSeedImporter(
    BitcoinPriceDbContext dbContext,
    IConfiguration configuration,
    ILogger<BitcoinPriceSeedImporter> logger
)
{
    public const string ResourceName
        = "Hodler.Integration.Repositories.BitcoinPrices.Seed.bitcoin-prices.csv.gz";

    private const string EnabledConfigurationPath = "Bitcoin:PricesSeed:Enabled";

    /// <summary>
    /// Starts the import when the seed is not fully stored yet and returns the number of rows that
    /// were written.
    /// </summary>
    public async Task<int> ImportAsync(CancellationToken cancellationToken = default)
    {
        if (!IsEnabled())
        {
            logger.LogDebug(
                "The bitcoin price seed is disabled ({ConfigurationPath}=false).",
                EnabledConfigurationPath
            );

            return 0;
        }

        var points = await LoadSeedAsync(cancellationToken);

        if (points.Count == 0)
        {
            logger.LogWarning("The embedded bitcoin price seed is empty.");
            return 0;
        }

        var stopwatch = Stopwatch.StartNew();
        var inserted = 0;
        var completedCurrencies = 0;

        foreach (var group in points.GroupBy(point => point.Currency).OrderBy(group => group.Key))
        {
            var first = group.Min(point => point.Date);
            var last = group.Max(point => point.Date);
            var seedCount = group.Count();

            // A currency whose range is already fully populated is skipped without parsing or
            // inserting anything; the count is indexed and cheap.
            var existingCount = await dbContext
                .BitcoinPrices
                .CountAsync(
                    price =>
                        price.Currency == group.Key
                        && price.Date >= first
                        && price.Date <= last,
                    cancellationToken
                );

            if (existingCount == seedCount)
            {
                completedCurrencies++;
                continue;
            }

            var insertedForCurrency = await BitcoinPriceBulkWriter.InsertMissingAsync(
                dbContext,
                group.ToList(),
                cancellationToken
            );

            inserted += insertedForCurrency;

            if (insertedForCurrency > 0)
                logger.LogInformation(
                    "Bitcoin price seed: {Currency} ({From:yyyy-MM-dd}..{To:yyyy-MM-dd}) inserted {Inserted} of {Total} rows ({Existing} already stored).",
                    FiatCurrency.GetById(group.Key).Ticker,
                    first,
                    last,
                    insertedForCurrency,
                    seedCount,
                    existingCount
                );
        }

        logger.LogInformation(
            "Bitcoin price seed imported {Inserted} rows in {ElapsedMilliseconds} ms ({CompletedCurrencies} currencies already complete).",
            inserted,
            stopwatch.ElapsedMilliseconds,
            completedCurrencies
        );

        return inserted;
    }

    private async Task<IReadOnlyList<BitcoinPriceSeedPoint>> LoadSeedAsync(
        CancellationToken cancellationToken
    )
    {
        await using var stream = typeof(BitcoinPriceSeedImporter)
            .Assembly
            .GetManifestResourceStream(ResourceName);

        if (stream is null)
            throw new InvalidOperationException(
                $"The embedded bitcoin price seed '{ResourceName}' is missing from the assembly."
            );

        return await BitcoinPriceCsv.ReadCompressedAsync(stream, cancellationToken);
    }

    private bool IsEnabled()
    {
        var raw = configuration[EnabledConfigurationPath];

        return string.IsNullOrWhiteSpace(raw)
               || !bool.TryParse(raw, out var enabled)
               || enabled;
    }
}
