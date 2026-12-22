using System.Globalization;
using System.IO.Compression;
using System.Text;

namespace Hodler.PriceHistoryImport.Sources;

/// <summary>
/// ECB reference rates (daily, EUR based, business days only). Used to derive every non-USD,
/// non-EUR currency from the BTC/EUR series: <c>BTC-XXX = BTC-EUR × XXX per EUR</c>.
/// </summary>
/// <remarks>
/// The per-currency SDMX endpoint is frequently slow or hangs during release builds. The daily
/// reference-rate CSV contains every currency in one small download, so it is fetched once and
/// filtered locally for each currency.
/// </remarks>
internal sealed class EcbFxSource(CachedHttpClient httpClient)
{
    private const string Url = "https://www.ecb.europa.eu/stats/eurofxref/eurofxref-hist.zip";

    private IReadOnlyDictionary<DateOnly, IReadOnlyDictionary<string, decimal>>? _ratesByDate;

    public async Task<IReadOnlyDictionary<DateOnly, decimal>> GetDailyRatesAsync(
        string currencyTicker,
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken = default
    )
    {
        var ratesByDate = await LoadRatesAsync(cancellationToken);
        var rates = new Dictionary<DateOnly, decimal>();

        foreach (var (date, dayRates) in ratesByDate)
        {
            if (date < from || date > to)
                continue;

            if (dayRates.TryGetValue(currencyTicker, out var rate) && rate > 0)
                rates[date] = rate;
        }

        return rates;
    }

    private async Task<IReadOnlyDictionary<DateOnly, IReadOnlyDictionary<string, decimal>>> LoadRatesAsync(
        CancellationToken cancellationToken
    )
    {
        if (_ratesByDate is not null)
            return _ratesByDate;

        var archiveBytes = await httpClient.GetBytesAsync(Url, cancellationToken);
        using var archive = new ZipArchive(new MemoryStream(archiveBytes), ZipArchiveMode.Read);
        var entry =
            archive.GetEntry("eurofxref-hist.csv")
            ?? archive.Entries.FirstOrDefault()
            ?? throw new InvalidOperationException("The ECB reference-rate archive is empty.");
        using var reader = new StreamReader(entry.Open(), Encoding.UTF8);
        var body = await reader.ReadToEndAsync(cancellationToken);
        var lines = body.Split('\n', StringSplitOptions.RemoveEmptyEntries);

        if (lines.Length == 0)
            return _ratesByDate = new Dictionary<DateOnly, IReadOnlyDictionary<string, decimal>>();

        var header = CsvLine.Split(lines[0].TrimEnd('\r'));
        var dateIndex = Array.FindIndex(
            header,
            column => string.Equals(column.Trim(), "Date", StringComparison.OrdinalIgnoreCase)
        );

        if (dateIndex < 0)
            throw new InvalidOperationException("Unexpected ECB reference-rate CSV header.");

        var currencyIndices = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);

        for (var index = 0; index < header.Length; index++)
        {
            if (index != dateIndex)
                currencyIndices[header[index].Trim()] = index;
        }

        var ratesByDate = new Dictionary<DateOnly, IReadOnlyDictionary<string, decimal>>();

        foreach (var line in lines.Skip(1))
        {
            var fields = CsvLine.Split(line.TrimEnd('\r'));

            if (fields.Length <= dateIndex)
                continue;

            if (!DateOnly.TryParseExact(
                    fields[dateIndex].Trim(),
                    "yyyy-MM-dd",
                    CultureInfo.InvariantCulture,
                    DateTimeStyles.None,
                    out var date
                ))
                continue;

            var dayRates = new Dictionary<string, decimal>(StringComparer.OrdinalIgnoreCase);

            foreach (var (currency, index) in currencyIndices)
            {
                if (index >= fields.Length)
                    continue;

                if (!decimal.TryParse(
                        fields[index].Trim(),
                        NumberStyles.Float,
                        CultureInfo.InvariantCulture,
                        out var rate
                    ))
                    continue;

                if (rate > 0)
                    dayRates[currency] = rate;
            }

            ratesByDate[date] = dayRates;
        }

        _ratesByDate = ratesByDate;
        return ratesByDate;
    }
}
