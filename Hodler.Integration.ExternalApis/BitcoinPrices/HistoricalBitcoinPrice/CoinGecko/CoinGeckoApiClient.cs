using System.Globalization;
using System.Net;
using System.Text.Json;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice.CoinGecko;

/// <summary>
/// Keyless historical price source backed by CoinGecko's public market-chart endpoint. The free
/// plan only serves roughly the last year, so the embedded seed owns the older history and this
/// client is used for the recent gap (or as the fallback when CoinDesk is not configured).
/// </summary>
public sealed class CoinGeckoApiClient(
    IHttpClientFactory httpClientFactory,
    IConfiguration configuration,
    ILogger<CoinGeckoApiClient> logger
) : ICoinGeckoApiClient
{
    internal const string HttpClientName = nameof(CoinGeckoApiClient);

    internal const int DefaultMaxDays = 365;

    private const string BaseUrlConfigurationPath = "ExternalApis:CoinGecko:BaseUrl";
    private const string MaxDaysConfigurationPath = "ExternalApis:CoinGecko:MaxDays";
    private const string DefaultBaseUrl = "https://api.coingecko.com/api/v3";

    private const long MillisecondsPerDay = 86_400_000;

    public async Task<IReadOnlyCollection<IBitcoinPrice>> GetHistoricalDailyBitcoinPricesAsync(
        FiatCurrency fiatCurrency,
        DateOnly startDate,
        DateOnly endDate,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(fiatCurrency);

        if (startDate > endDate)
            return [];

        // Only closed days are requested. Today's price comes from the spot provider, exactly
        // like the CoinDesk path, so both providers return the same daily closes.
        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        var lastClosedDay = today.AddDays(-1);
        var earliestDay = today.AddDays(-MaxDays);

        var from = startDate < earliestDay ? earliestDay : startDate;
        var to = endDate > lastClosedDay ? lastClosedDay : endDate;

        if (from > to)
        {
            logger.LogDebug(
                "CoinGecko only serves the last {MaxDays} days; {StartDate}..{EndDate} is outside that window",
                MaxDays,
                startDate,
                endDate
            );

            return [];
        }

        try
        {
            var client = httpClientFactory.CreateClient(HttpClientName);
            var baseUrl = configuration[BaseUrlConfigurationPath];

            if (string.IsNullOrWhiteSpace(baseUrl))
                baseUrl = DefaultBaseUrl;

            var requestUri = baseUrl.TrimEnd('/')
                + $"/coins/bitcoin/market_chart/range?vs_currency={fiatCurrency.Ticker.ToLowerInvariant()}"
                + $"&from={from.ToUnixTimeSeconds()}&to={to.AddDays(1).ToUnixTimeSeconds()}";

            using var response = await client.GetAsync(requestUri, cancellationToken);

            if (!response.IsSuccessStatusCode)
            {
                logger.LogWarning(
                    "CoinGecko returned HTTP {StatusCode} for the {Currency} historical price request; serving the stored prices instead",
                    (int)response.StatusCode,
                    fiatCurrency.Ticker
                );

                return [];
            }

            await using var stream = await response.Content.ReadAsStreamAsync(cancellationToken);
            using var document = await JsonDocument.ParseAsync(
                stream,
                cancellationToken: cancellationToken
            );

            return Parse(fiatCurrency, from, to, document.RootElement);
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception exception) when (exception is not OutOfMemoryException)
        {
            logger.LogWarning(
                exception,
                "Could not retrieve historical bitcoin prices from CoinGecko for {Currency}",
                fiatCurrency.Ticker
            );

            return [];
        }
    }

    private int MaxDays =>
        int.TryParse(
            configuration[MaxDaysConfigurationPath],
            NumberStyles.Integer,
            CultureInfo.InvariantCulture,
            out var value
        ) && value > 0
            ? Math.Min(value, DefaultMaxDays)
            : DefaultMaxDays;

    internal static IReadOnlyCollection<IBitcoinPrice> Parse(
        FiatCurrency fiatCurrency,
        DateOnly from,
        DateOnly to,
        JsonElement root
    )
    {
        if (!root.TryGetProperty("prices", out var samples)
            || samples.ValueKind != JsonValueKind.Array)
            return [];

        // The endpoint returns samples (hourly for short ranges); the last sample of a UTC day
        // is its close, which matches the daily candles of the other sources.
        var closes = new SortedDictionary<DateOnly, decimal>();

        foreach (var sample in samples.EnumerateArray())
        {
            if (sample.ValueKind != JsonValueKind.Array || sample.GetArrayLength() < 2)
                continue;

            if (!sample[0].TryGetInt64(out var timestamp)
                || !sample[1].TryGetDecimal(out var close)
                || close <= 0)
                continue;

            var date = DateOnly.FromDateTime(
                DateTimeOffset.FromUnixTimeMilliseconds(timestamp).UtcDateTime
            );

            if (date < from || date > to)
                continue;

            closes[date] = close;
        }

        return closes
            .Select(entry => (IBitcoinPrice)new BitcoinPrice(
                entry.Key,
                fiatCurrency,
                new FiatAmount(entry.Value, fiatCurrency)
            ))
            .ToList();
    }
}
