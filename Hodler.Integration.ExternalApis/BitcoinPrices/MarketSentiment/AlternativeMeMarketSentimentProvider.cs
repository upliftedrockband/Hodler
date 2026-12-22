using System.Globalization;
using System.Net.Http.Json;
using System.Text.Json.Serialization;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Integration.ExternalApis.Caching;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.ExternalApis.BitcoinPrices.MarketSentiment;

/// <summary>
/// Reads the Crypto Fear &amp; Greed Index from alternative.me and caches the
/// reading in Redis.
///
/// The publisher updates the index once a day and reports how long it will be
/// until the next value (<c>time_until_update</c>), so the cached entry expires
/// exactly then instead of on a fixed timer. A failed request degrades to
/// "unavailable" rather than throwing: the insights card explains that the index
/// could not be reached instead of failing the whole page.
/// </summary>
public sealed class AlternativeMeMarketSentimentProvider(
    IHttpClientFactory httpClientFactory,
    IDistributedCache cache,
    IConfiguration configuration,
    ILogger<AlternativeMeMarketSentimentProvider> logger
) : IMarketSentimentProvider
{
    internal const string HttpClientName = nameof(AlternativeMeMarketSentimentProvider);

    private const string CacheKey = "market-sentiment:fear-and-greed";

    internal const string UrlConfigurationPath = "ExternalApis:AlternativeMe:Url";

    internal const string DefaultUrl = "https://api.alternative.me/fng/?limit=1";

    /// <summary>
    /// A reading is a daily value, but a broken or missing <c>time_until_update</c>
    /// must not pin a stale score forever. One hour is long enough to spare the
    /// publisher and short enough to recover from a bad payload.
    /// </summary>
    internal static readonly TimeSpan FallbackLifetime = TimeSpan.FromHours(1);

    /// <summary>
    /// Lower bound for a publisher-supplied lifetime: a remaining time of a few
    /// seconds would turn every page view into an upstream call.
    /// </summary>
    private static readonly TimeSpan MinimumLifetime = TimeSpan.FromMinutes(1);

    /// <summary>Upper bound so a malformed remaining time cannot cache forever.</summary>
    private static readonly TimeSpan MaximumLifetime = TimeSpan.FromDays(1);

    public async Task<MarketSentimentReading?> GetLatestAsync(
        CancellationToken cancellationToken = default
    )
    {
        var cached = await cache.TryGetAsync<CachedMarketSentiment>(
            CacheKey,
            logger,
            cancellationToken
        );

        if (cached?.ToModel() is { } cachedReading)
            return cachedReading;

        var reading = await FetchAsync(cancellationToken);

        if (reading is null)
            return null;

        await cache.SetAsync(
            CacheKey,
            CachedMarketSentiment.From(reading),
            CacheEntryOptions.ExpiresIn(LifetimeFor(reading)),
            logger,
            cancellationToken
        );

        return reading;
    }

    /// <summary>
    /// The entry lives until the publisher's next update, clamped to a sane
    /// window. An update already due falls back to the default lifetime.
    /// </summary>
    private static TimeSpan LifetimeFor(MarketSentimentReading reading, DateTimeOffset? now = null)
    {
        ArgumentNullException.ThrowIfNull(reading);

        if (reading.NextUpdateAt is not { } nextUpdateAt)
            return FallbackLifetime;

        var remaining = nextUpdateAt - (now ?? DateTimeOffset.UtcNow);

        if (remaining < MinimumLifetime)
            return FallbackLifetime;

        return remaining > MaximumLifetime ? MaximumLifetime : remaining;
    }

    private async Task<MarketSentimentReading?> FetchAsync(CancellationToken cancellationToken)
    {
        var url = configuration[UrlConfigurationPath];

        if (string.IsNullOrWhiteSpace(url))
            url = DefaultUrl;

        try
        {
            var client = httpClientFactory.CreateClient(HttpClientName);
            using var response = await client.GetAsync(url, cancellationToken);
            response.EnsureSuccessStatusCode();

            var payload = await response.Content.ReadFromJsonAsync<FearAndGreedResponse>(
                cancellationToken
            );

            return payload?.Data is { Length: > 0 } data ? ToReading(data[0]) : null;
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            logger.LogWarning(
                "Could not read the fear and greed index ({ExceptionType})",
                ex.GetType().Name
            );
            return null;
        }
    }

    private static MarketSentimentReading? ToReading(FearAndGreedEntry entry)
    {
        if (
            !int.TryParse(
                entry.Value,
                NumberStyles.Integer,
                CultureInfo.InvariantCulture,
                out var value
            )
        )
            return null;

        var updatedAt = ParseUnixSeconds(entry.Timestamp) ?? DateTimeOffset.UtcNow;
        var untilUpdate = ParseSeconds(entry.TimeUntilUpdate);

        var nextUpdateAt = untilUpdate > TimeSpan.Zero
            ? DateTimeOffset.UtcNow + untilUpdate
            : (DateTimeOffset?)null;

        return MarketSentimentReading.FromReading(value, updatedAt, nextUpdateAt);
    }

    private static DateTimeOffset? ParseUnixSeconds(string? raw) =>
        long.TryParse(raw, NumberStyles.Integer, CultureInfo.InvariantCulture, out var seconds)
        && seconds > 0
            ? DateTimeOffset.FromUnixTimeSeconds(seconds)
            : null;

    private static TimeSpan? ParseSeconds(string? raw) =>
        long.TryParse(raw, NumberStyles.Integer, CultureInfo.InvariantCulture, out var seconds)
        && seconds > 0
            ? TimeSpan.FromSeconds(seconds)
            : null;

    /// <summary>What alternative.me returns; numbers arrive as strings.</summary>
    private sealed record FearAndGreedResponse(FearAndGreedEntry[]? Data);

    private sealed record FearAndGreedEntry(
        string? Value,
        string? Timestamp,
        [property: JsonPropertyName("time_until_update")] string? TimeUntilUpdate
    );

    /// <summary>
    /// The cached shape. The domain model has no setters, so it is rebuilt from
    /// these three values after deserialization.
    /// </summary>
    private sealed record CachedMarketSentiment(
        int Value,
        DateTimeOffset UpdatedAt,
        DateTimeOffset? NextUpdateAt
    )
    {
        public static CachedMarketSentiment From(MarketSentimentReading reading) =>
            new(reading.Value, reading.UpdatedAt, reading.NextUpdateAt);

        public MarketSentimentReading? ToModel() =>
            Value is >= 0 and <= 100
                ? MarketSentimentReading.FromReading(Value, UpdatedAt, NextUpdateAt)
                : null;
    }
}
