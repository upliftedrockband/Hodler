using System.Text.Json;
using Hodler.Integration.Repositories.BitcoinPrices.Seed;

namespace Hodler.PriceHistoryImport;

internal sealed record SeedMetadata(
    DateTimeOffset GeneratedAt,
    string From,
    string To,
    string Floor,
    string UsdSource,
    string EurSource,
    string OtherCurrencies,
    string RecentFallback,
    int Rows,
    IReadOnlyDictionary<string, int> CurrencyRows
);

internal static class SeedFile
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        WriteIndented = true,
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase
    };

    public static async Task WriteAsync(
        string outputPath,
        IReadOnlyList<BitcoinPriceSeedPoint> points,
        SeedMetadata metadata,
        CancellationToken cancellationToken
    )
    {
        var fullPath = Path.GetFullPath(outputPath);
        Directory.CreateDirectory(Path.GetDirectoryName(fullPath)!);

        await using (var file = File.Create(fullPath))
            await BitcoinPriceCsv.WriteCompressedAsync(file, points, cancellationToken);

        var metadataPath = MetadataPath(fullPath);

        await File.WriteAllTextAsync(
            metadataPath,
            JsonSerializer.Serialize(metadata, JsonOptions),
            cancellationToken
        );

        var size = new FileInfo(fullPath).Length;

        Console.WriteLine($"Wrote {points.Count} rows to {fullPath} ({size / 1024} KB)");
        Console.WriteLine($"Wrote metadata to {metadataPath}");
    }

    public static string MetadataPath(string outputPath) =>
        outputPath.EndsWith(".csv.gz", StringComparison.OrdinalIgnoreCase)
            ? outputPath[..^".csv.gz".Length] + ".seed.json"
            : outputPath + ".seed.json";
}
