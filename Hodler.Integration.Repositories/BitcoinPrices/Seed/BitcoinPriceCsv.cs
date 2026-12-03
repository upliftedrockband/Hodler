using System.Globalization;
using System.IO.Compression;
using System.Text;
using Hodler.Domain.Shared.Models;

namespace Hodler.Integration.Repositories.BitcoinPrices.Seed;

/// <summary>
/// The canonical seed format: a gzip compressed CSV with a <c>date,currency,close</c> header.
/// Dates are UTC days, currencies are tickers (for example <c>USD</c>) and values use the
/// invariant culture, so the file is identical on every machine.
/// </summary>
public static class BitcoinPriceCsv
{
    private const string Header = "date,currency,close";
    private const string DateFormat = "yyyy-MM-dd";

    public static async Task<IReadOnlyList<BitcoinPriceSeedPoint>> ReadCompressedAsync(
        Stream compressed,
        CancellationToken cancellationToken = default
    )
    {
        await using var gzip = new GZipStream(compressed, CompressionMode.Decompress, leaveOpen: true);

        return await ReadAsync(gzip, cancellationToken);
    }

    public static async Task<IReadOnlyList<BitcoinPriceSeedPoint>> ReadAsync(
        Stream stream,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(stream);

        using var reader = new StreamReader(stream, Encoding.UTF8, leaveOpen: true);
        var points = new List<BitcoinPriceSeedPoint>();
        var lineNumber = 0;

        while (await reader.ReadLineAsync(cancellationToken) is { } line)
        {
            lineNumber++;

            var trimmed = line.Trim();

            if (trimmed.Length == 0 || trimmed.StartsWith('#') || trimmed == Header)
                continue;

            points.Add(Parse(lineNumber, trimmed));
        }

        return points;
    }

    public static async Task WriteCompressedAsync(
        Stream target,
        IEnumerable<BitcoinPriceSeedPoint> points,
        CancellationToken cancellationToken = default
    )
    {
        await using var gzip = new GZipStream(target, CompressionLevel.SmallestSize, leaveOpen: true);

        await WriteAsync(gzip, points, cancellationToken);
    }

    public static async Task WriteAsync(
        Stream stream,
        IEnumerable<BitcoinPriceSeedPoint> points,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(points);
        ArgumentNullException.ThrowIfNull(stream);

        await using var writer = new StreamWriter(stream, new UTF8Encoding(false), leaveOpen: true);

        await writer.WriteLineAsync(Header);

        foreach (var point in points)
        {
            cancellationToken.ThrowIfCancellationRequested();

            var currency = FiatCurrency.GetById(point.Currency).Ticker;

            await writer.WriteLineAsync(
                $"{point.Date.ToString(DateFormat, CultureInfo.InvariantCulture)},{currency},{point.Close.ToString(CultureInfo.InvariantCulture)}"
            );
        }

        await writer.FlushAsync(cancellationToken);
    }

    /// <summary>
    /// Parses a single <c>date,ticker,close</c> line. Exposed for the import tool, which reuses
    /// the exact same validation as the runtime seeder.
    /// </summary>
    public static BitcoinPriceSeedPoint ParseLine(string line, int lineNumber = 0)
    {
        var trimmed = line.Trim();
        var parts = trimmed.Split(',');

        return parts.Length == 3
            ? Parse(lineNumber, trimmed)
            : throw new FormatException($"Invalid seed line {lineNumber}: '{line}'.");
    }

    private static BitcoinPriceSeedPoint Parse(int lineNumber, string line)
    {
        var parts = line.Split(',');

        if (parts.Length != 3)
            throw new FormatException($"Invalid seed line {lineNumber}: expected 3 columns, got {parts.Length}.");

        if (!DateOnly.TryParseExact(
                parts[0],
                DateFormat,
                CultureInfo.InvariantCulture,
                DateTimeStyles.None,
                out var date
            ))
            throw new FormatException($"Invalid seed date on line {lineNumber}: '{parts[0]}'.");

        FiatCurrency currency;

        try
        {
            currency = FiatCurrency.GetByTicker(parts[1]);
        }
        catch (ArgumentOutOfRangeException exception)
        {
            throw new FormatException($"Unknown seed currency on line {lineNumber}: '{parts[1]}'.", exception);
        }

        if (!decimal.TryParse(
                parts[2],
                NumberStyles.Number,
                CultureInfo.InvariantCulture,
                out var close
            ) || close <= 0)
            throw new FormatException($"Invalid seed close on line {lineNumber}: '{parts[2]}'.");

        return new BitcoinPriceSeedPoint(date, currency.Id, close);
    }
}
