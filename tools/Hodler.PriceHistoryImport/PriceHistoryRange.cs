using Hodler.Domain.Shared.Models;
using Hodler.Integration.Repositories.BitcoinPrices.Context;
using Microsoft.EntityFrameworkCore;

namespace Hodler.PriceHistoryImport;

internal static class PriceHistoryRange
{
    public static (DateOnly From, DateOnly To) Resolve(CommandOptions options)
    {
        var from = options.GetDate("from") ?? PriceSeriesBuilder.Floor;
        var to = options.GetDate("to") ?? DateOnly.FromDateTime(DateTime.UtcNow.AddDays(-1));

        if (from < PriceSeriesBuilder.Floor)
            from = PriceSeriesBuilder.Floor;

        if (from > to)
            throw new ArgumentException(
                $"The range {from:yyyy-MM-dd}..{to:yyyy-MM-dd} is invalid."
            );

        return (from, to);
    }

    public static BitcoinPriceDbContext CreateDbContext(string connectionString)
    {
        var options = new DbContextOptionsBuilder<BitcoinPriceDbContext>()
            .UseNpgsql(connectionString)
            .Options;

        return new BitcoinPriceDbContext(options);
    }

    public static string RequireConnectionString(CommandOptions options)
    {
        var connectionString = options.Get("connection")
                               ?? Environment.GetEnvironmentVariable("ConnectionStrings__HodlerDb")
                               ?? Environment.GetEnvironmentVariable("ConnectionStrings__hodler-db");

        if (string.IsNullOrWhiteSpace(connectionString))
            throw new ArgumentException(
                "Provide the database with --connection \"<Npgsql connection string>\", ConnectionStrings__HodlerDb or the legacy ConnectionStrings__hodler-db."
            );

        return connectionString;
    }

    public static string Ticker(int currencyId) => FiatCurrency.GetById(currencyId).Ticker;
}
