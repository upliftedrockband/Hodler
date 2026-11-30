using System.Globalization;

namespace Hodler.PriceHistoryImport.Sources;

/// <summary>
/// ECB reference rates (daily, EUR based, business days only). Used to derive every non-USD,
/// non-EUR currency from the BTC/EUR series: <c>BTC-XXX = BTC-EUR × XXX per EUR</c>.
/// </summary>
internal sealed class EcbFxSource(CachedHttpClient httpClient)
{
    public async Task<IReadOnlyDictionary<DateOnly, decimal>> GetDailyRatesAsync(
        string currencyTicker,
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken
    )
    {
        var url
            = "https://data-api.ecb.europa.eu/service/data/EXR/D."
              + $"{currencyTicker}.EUR.SP00.A?startPeriod={from:yyyy-MM-dd}&endPeriod={to:yyyy-MM-dd}&format=csvdata";

        var body = await httpClient.GetStringAsync(url, cancellationToken);

        var lines = body.Split('\n', StringSplitOptions.RemoveEmptyEntries);

        if (lines.Length == 0)
            return new Dictionary<DateOnly, decimal>();

        var header = CsvLine.Split(lines[0].TrimEnd('\r'));
        var periodIndex = Array.IndexOf(header, "TIME_PERIOD");
        var valueIndex = Array.IndexOf(header, "OBS_VALUE");

        if (periodIndex < 0 || valueIndex < 0)
            throw new InvalidOperationException(
                $"Unexpected ECB CSV header for {currencyTicker}."
            );

        var rates = new Dictionary<DateOnly, decimal>();

        foreach (var line in lines.Skip(1))
        {
            var fields = CsvLine.Split(line.TrimEnd('\r'));

            if (fields.Length <= Math.Max(periodIndex, valueIndex))
                continue;

            if (!DateOnly.TryParseExact(
                    fields[periodIndex],
                    "yyyy-MM-dd",
                    CultureInfo.InvariantCulture,
                    DateTimeStyles.None,
                    out var date
                ))
                continue;

            if (!decimal.TryParse(
                    fields[valueIndex],
                    NumberStyles.Float,
                    CultureInfo.InvariantCulture,
                    out var rate
                ))
                continue;

            if (rate <= 0)
                continue;

            rates[date] = rate;
        }

        return rates;
    }
}
