using Hodler.Integration.Repositories.BitcoinPrices.Context;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using NpgsqlTypes;

namespace Hodler.Integration.Repositories.BitcoinPrices.Seed;

/// <summary>
/// Inserts seed rows without ever overwriting prices that are already stored. The statement uses
/// <c>ON CONFLICT DO NOTHING</c> on the natural key, so concurrent instances booting against the
/// same database cannot race or fail on the primary key.
/// </summary>
public static class BitcoinPriceBulkWriter
{
    public const int BatchSize = 5_000;

    private const string InsertSql = """
        INSERT INTO "BitcoinPrices" ("Date", "Currency", "Close", "CreatedBy", "CreatedAt")
        SELECT seed."Date", seed."Currency", seed."Close", @createdBy, @createdAt
        FROM unnest(@dates::date[], @currencies::integer[], @closes::numeric[])
            AS seed("Date", "Currency", "Close")
        ON CONFLICT ("Date", "Currency") DO NOTHING
        """;

    public static async Task<int> InsertMissingAsync(
        BitcoinPriceDbContext dbContext,
        IReadOnlyCollection<BitcoinPriceSeedPoint> points,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(dbContext);
        ArgumentNullException.ThrowIfNull(points);

        if (points.Count == 0)
            return 0;

        var inserted = 0;
        var createdAt = DateTimeOffset.UtcNow;

        foreach (var batch in points.Chunk(BatchSize))
        {
            var parameters = new object[]
            {
                new NpgsqlParameter("dates", NpgsqlDbType.Array | NpgsqlDbType.Date)
                {
                    Value = batch.Select(point => point.Date).ToArray()
                },
                new NpgsqlParameter("currencies", NpgsqlDbType.Array | NpgsqlDbType.Integer)
                {
                    Value = batch.Select(point => point.Currency).ToArray()
                },
                new NpgsqlParameter("closes", NpgsqlDbType.Array | NpgsqlDbType.Numeric)
                {
                    Value = batch.Select(point => point.Close).ToArray()
                },
                new NpgsqlParameter("createdBy", NpgsqlDbType.Uuid) { Value = Guid.Empty },
                new NpgsqlParameter("createdAt", NpgsqlDbType.TimestampTz) { Value = createdAt }
            };

            inserted += await dbContext.Database.ExecuteSqlRawAsync(
                InsertSql,
                parameters,
                cancellationToken
            );
        }

        return inserted;
    }
}
