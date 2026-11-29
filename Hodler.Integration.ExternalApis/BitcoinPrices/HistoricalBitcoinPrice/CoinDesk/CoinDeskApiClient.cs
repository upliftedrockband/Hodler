using System.Globalization;
using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Hodler.Domain.BitcoinPrices.Failures;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.ExternalApis.Caching;
using Mapster;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using ZLinq;

namespace Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice.CoinDesk;

public class CoinDeskApiClient : ICoinDeskApiClient
{
    /// <summary>
    /// CoinDesk serves at most 2000 daily candles per request; longer ranges are paginated.
    /// </summary>
    internal const int MaxPageSize = 2000;

    /// <summary>
    /// A 2000-day page covers more than five decades; ten pages are a hard stop so a misbehaving
    /// response can never turn one sync into an unbounded number of requests.
    /// </summary>
    internal const int MaxPagesPerRequest = 10;

    internal const string HttpClientName = nameof(CoinDeskApiClient);

    private const string QuotaName = "coindesk";
    private const string ApiKeyConfigurationPath = "ExternalApis:CoinDesk:ApiKey";
    private const string PageRequestIntervalConfigurationPath
        = "ExternalApis:CoinDesk:PageRequestIntervalMilliseconds";
    private const string FailureCooldownConfigurationPath
        = "ExternalApis:CoinDesk:FailureCooldownMinutes";
    private const string RateLimitFallbackConfigurationPath
        = "ExternalApis:CoinDesk:RateLimitFallbackMinutes";

    // The key used by the free plans is limited to one request per second, so paging pauses
    // between requests by default. Paid plans can lower this.
    private const int DefaultPageRequestIntervalMilliseconds = 1100;
    private const int DefaultFailureCooldownMinutes = 5;
    private const int DefaultRateLimitFallbackMinutes = 60;

    private const long SecondsPerDay = 86_400;

    /// <summary>
    /// CoinDesk reports quota rejections as an error payload with this type.
    /// </summary>
    private const long RateLimitErrorType = 99;

    private static readonly TimeSpan MaximumRateLimitPause = TimeSpan.FromDays(31);

    private readonly IConfiguration _configuration;
    private readonly IHttpClientFactory _httpClientFactory;
    private readonly ILogger<CoinDeskApiClient> _logger;
    private readonly ExternalApiQuotaGate _quotaGate;

    public CoinDeskApiClient(
        ILogger<CoinDeskApiClient> logger,
        IHttpClientFactory httpClientFactory,
        IConfiguration configuration,
        ExternalApiQuotaGate quotaGate
    )
    {
        _logger = logger;
        _httpClientFactory = httpClientFactory;
        _configuration = configuration;
        _quotaGate = quotaGate;
    }

    /// <summary>
    /// Retrieves the daily candles of the requested interval. The call is quota aware: when CoinDesk
    /// reports a rate limit the reset instant is persisted and later calls return immediately (the
    /// caller keeps serving whatever is stored in the database) instead of retrying every request.
    /// </summary>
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

        var pausedUntil = await _quotaGate.GetPausedUntilAsync(QuotaName, cancellationToken);

        if (pausedUntil is { } pause)
        {
            _logger.LogDebug(
                "Historical price requests are paused until {PausedUntil}; returning no new prices",
                pause
            );

            return [];
        }

        try
        {
            var client = CreateClient();
            var prices = new List<IBitcoinPrice>();
            var startOfRangeUnix = startDate.ToUnixTimeSeconds();
            var endOfRangeUnix = endDate.ToUnixTimeSeconds() + SecondsPerDay - 1;
            var pageSize = (int)Math.Min(
                endDate.DayNumber - startDate.DayNumber + 1,
                MaxPageSize
            );
            var toUnix = endOfRangeUnix;
            var requestCount = 0;

            while (true)
            {
                if (requestCount > 0)
                    await Task.Delay(PageRequestInterval, cancellationToken);

                if (requestCount >= MaxPagesPerRequest)
                {
                    _logger.LogWarning(
                        "Stopped after {PageCount} CoinDesk pages while requesting {StartDate}..{EndDate}; the requested range is incomplete",
                        MaxPagesPerRequest,
                        startDate,
                        endDate
                    );

                    break;
                }

                requestCount++;

                var requestUri = BuildRequestUri(fiatCurrency, pageSize, toUnix);

                using var response = await client.GetAsync(requestUri, cancellationToken);

                if (!response.IsSuccessStatusCode)
                {
                    await HandleUnsuccessfulResponseAsync(response, cancellationToken);
                    break;
                }

                var payload = await response.Content.ReadFromJsonAsync<CoinDeskOhlcvResponse>(
                    Converter.Settings,
                    cancellationToken
                );

                if (payload?.Err is { Type: not 0 } error)
                {
                    if (error.Type == RateLimitErrorType)
                        await PauseUntilRateLimitAsync(response, Describe(error), cancellationToken);
                    else
                    {
                        await PauseAfterFailureAsync(cancellationToken);

                        _logger.LogWarning(
                            "CoinDesk rejected the historical price request: {Reason}",
                            Describe(error)
                        );
                    }

                    break;
                }

                if (payload?.Data is not { Length: > 0 } candles)
                    break;

                prices.AddRange(
                    candles
                        .Where(candle =>
                            candle.Timestamp >= startOfRangeUnix && candle.Timestamp <= endOfRangeUnix)
                        .Select(candle => candle.Adapt<BitcoinPrice>())
                );

                // Walk backwards one page at a time. The page itself moves the cursor; an empty
                // page or reaching the requested start date ends the loop, so no duplicate request
                // is ever issued for the same window.
                var oldestUnix = candles.Min(candle => candle.Timestamp);
                var previousPageEndUnix = oldestUnix - SecondsPerDay;

                if (previousPageEndUnix < startOfRangeUnix)
                    break;

                toUnix = previousPageEndUnix;
            }

            return prices
                .AsValueEnumerable()
                .Distinct()
                .OrderBy(price => price.Date)
                .ToList();
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (DomainException)
        {
            // Missing configuration must stay visible instead of turning into "no prices".
            throw;
        }
        catch (Exception exception)
        {
            await PauseAfterFailureAsync(CancellationToken.None);

            _logger.LogWarning(
                exception,
                "Error while retrieving historical bitcoin prices from CoinDesk; pausing requests for {Cooldown}",
                FailureCooldown
            );

            return [];
        }
    }

    private TimeSpan PageRequestInterval => TimeSpan.FromMilliseconds(
        Math.Max(0, ReadInt(PageRequestIntervalConfigurationPath, DefaultPageRequestIntervalMilliseconds))
    );

    private TimeSpan FailureCooldown => TimeSpan.FromMinutes(
        Math.Max(1, ReadInt(FailureCooldownConfigurationPath, DefaultFailureCooldownMinutes))
    );

    private TimeSpan RateLimitFallback => TimeSpan.FromMinutes(
        Math.Max(1, ReadInt(RateLimitFallbackConfigurationPath, DefaultRateLimitFallbackMinutes))
    );

    private static string BuildRequestUri(FiatCurrency fiatCurrency, int pageSize, long toUnix) =>
        Endpoints.HistoricalDailyBitcoinPrice
        + $"?market=cadli&instrument=BTC-{fiatCurrency.Ticker}&limit={pageSize}&aggregate=1&fill=true&apply_mapping=true&response_format=JSON&to_ts={toUnix}";

    private async Task HandleUnsuccessfulResponseAsync(
        HttpResponseMessage response,
        CancellationToken cancellationToken
    )
    {
        var reason = await ReadErrorReasonAsync(response, cancellationToken);

        if (response.StatusCode == HttpStatusCode.TooManyRequests)
        {
            await PauseUntilRateLimitAsync(response, reason, cancellationToken);
            return;
        }

        await PauseAfterFailureAsync(cancellationToken);

        _logger.LogWarning(
            "CoinDesk returned HTTP {StatusCode} ({Reason}) for the historical price request; pausing requests for {Cooldown}",
            (int)response.StatusCode,
            reason,
            FailureCooldown
        );
    }

    private async Task PauseUntilRateLimitAsync(
        HttpResponseMessage response,
        string reason,
        CancellationToken cancellationToken
    )
    {
        var pausedUntil = ResolveRateLimitReset(response);

        await _quotaGate.PauseUntilAsync(QuotaName, pausedUntil, cancellationToken);

        _logger.LogWarning(
            "CoinDesk rate limit reached: {Reason}. Historical price requests are paused until {PausedUntil} ({PausedMinutes} min); raise the API plan quota to sync sooner",
            reason,
            pausedUntil,
            (int)Math.Ceiling((pausedUntil - DateTimeOffset.UtcNow).TotalMinutes)
        );
    }

    private async Task PauseAfterFailureAsync(CancellationToken cancellationToken) =>
        await _quotaGate.PauseForAsync(QuotaName, FailureCooldown, cancellationToken);

    private DateTimeOffset ResolveRateLimitReset(HttpResponseMessage response)
    {
        var now = DateTimeOffset.UtcNow;
        var retryAfter = response.Headers.RetryAfter;

        if (retryAfter?.Delta is { } delta && delta > TimeSpan.Zero)
            return now + delta;

        if (retryAfter?.Date is { } date && date > now)
            return date;

        // CoinDesk reports the reset of the exhausted window in seconds. The header carries the
        // number of seconds until the *smallest* exceeded window resets, which is what we need.
        if (response.Headers.TryGetValues("x-ratelimit-reset", out var resetValues)
            && long.TryParse(
                resetValues.FirstOrDefault()?.Split(',')[0].Trim(),
                NumberStyles.Integer,
                CultureInfo.InvariantCulture,
                out var resetSeconds
            )
            && resetSeconds > 0)
        {
            var pause = TimeSpan.FromSeconds(resetSeconds);

            return now + (pause > MaximumRateLimitPause ? MaximumRateLimitPause : pause);
        }

        return now + RateLimitFallback;
    }

    private static async Task<string> ReadErrorReasonAsync(
        HttpResponseMessage response,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var payload = await response.Content.ReadFromJsonAsync<CoinDeskOhlcvResponse>(
                Converter.Settings,
                cancellationToken
            );

            if (payload?.Err is { } error && !string.IsNullOrWhiteSpace(error.Message))
                return Describe(error);
        }
        catch (JsonException)
        {
            // A non-JSON error page; the reason phrase below is good enough.
        }

        return response.ReasonPhrase ?? "no reason reported";
    }

    private static string Describe(Err error) =>
        string.IsNullOrWhiteSpace(error.Message)
            ? $"error type {error.Type}"
            : error.Message;

    private int ReadInt(string configurationPath, int defaultValue) =>
        int.TryParse(
            _configuration[configurationPath],
            NumberStyles.Integer,
            CultureInfo.InvariantCulture,
            out var value
        )
            ? value
            : defaultValue;

    private HttpClient CreateClient()
    {
        var client = _httpClientFactory.CreateClient(HttpClientName);
        var apiKey = _configuration[ApiKeyConfigurationPath];

        if (string.IsNullOrWhiteSpace(apiKey))
            throw DomainException.CreateFrom(new NoApiKeyProvidedFailure("CoinDesk API"));

        client.DefaultRequestHeaders.Add("Accept", "application/json");
        client.DefaultRequestHeaders.Add("X-API-Key", apiKey);

        return client;
    }

    private static class Endpoints
    {
        private const string BaseAddress = "https://data-api.coindesk.com/";
        public const string HistoricalDailyBitcoinPrice = BaseAddress + "index/cc/v1/historical/days";
    }

    private static class Converter
    {
        public static readonly JsonSerializerOptions Settings = new(JsonSerializerDefaults.General)
        {
            Converters =
            {
                InstrumentConverter.Singleton,
                new DateOnlyConverter(),
                new TimeOnlyConverter(),
                IsoDateTimeOffsetConverter.Singleton
            },
        };
    }
}
