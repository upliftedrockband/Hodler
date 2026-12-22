using CodeHollow.FeedReader;
using Hodler.Domain.BitcoinNews.Models;
using Hodler.Domain.BitcoinNews.Ports;
using Hodler.Integration.ExternalApis.Caching;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace Hodler.Integration.ExternalApis.BitcoinNews;

/// <summary>
/// Merges the configured Bitcoin RSS feeds into one cached headline list.
///
/// Feed markup is parsed with CodeHollow.FeedReader, but the documents are
/// fetched through the application's <see cref="IHttpClientFactory"/>, so the
/// shared resilience and telemetry handlers apply. One unreachable publisher
/// never blanks the list: its items are skipped and the rest are still served.
/// Refreshes are serialized, so the background service and a cache miss cannot
/// read the same feeds twice at once.
/// </summary>
public sealed class BitcoinNewsProvider(
    IHttpClientFactory httpClientFactory,
    IDistributedCache cache,
    IOptions<BitcoinNewsOptions> options,
    ILogger<BitcoinNewsProvider> logger
) : IBitcoinNewsProvider
{
    internal const string HttpClientName = nameof(BitcoinNewsProvider);

    private const string CacheKey = "bitcoin-news:latest";

    private readonly SemaphoreSlim _refreshGate = new(1, 1);

    public async Task<IReadOnlyList<BitcoinNewsArticle>> GetLatestAsync(
        CancellationToken cancellationToken = default
    )
    {
        var cached = await cache.TryGetAsync<CachedNewsFeed>(
            CacheKey,
            logger,
            cancellationToken
        );

        return cached is not null
            ? cached.ToArticles()
            : await RefreshAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<BitcoinNewsArticle>> RefreshAsync(
        CancellationToken cancellationToken = default
    )
    {
        await _refreshGate.WaitAsync(cancellationToken);

        try
        {
            var feeds = options.Value.Feeds;

            if (feeds.Length == 0)
            {
                logger.LogWarning("No Bitcoin news feeds are configured");
                return [];
            }

            var results = await Task.WhenAll(
                feeds.Select(feed => FetchFeedAsync(feed, cancellationToken))
            );

            var articles = Merge(results);

            if (articles.Count == 0)
                return [];

            await cache.SetAsync(
                CacheKey,
                CachedNewsFeed.From(articles),
                CacheEntryOptions.ExpiresIn(options.Value.CacheDuration),
                logger,
                cancellationToken
            );

            return articles;
        }
        finally
        {
            _refreshGate.Release();
        }
    }

    /// <summary>
    /// Deduplicates across feeds (the same story can be syndicated), keeps the
    /// newest headlines and caps the list so the response stays small.
    /// </summary>
    private List<BitcoinNewsArticle> Merge(
        IReadOnlyList<IReadOnlyList<BitcoinNewsArticle>> results
    ) =>
        results
            .SelectMany(feed => feed)
            .GroupBy(article => article.Url, StringComparer.OrdinalIgnoreCase)
            .Select(group => group.OrderByDescending(article => article.PublishedAt).First())
            .OrderByDescending(article => article.PublishedAt)
            .Take(options.Value.MaxArticles)
            .ToList();

    private async Task<IReadOnlyList<BitcoinNewsArticle>> FetchFeedAsync(
        FeedOptions feed,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var client = httpClientFactory.CreateClient(HttpClientName);
            using var response = await client.GetAsync(feed.Url, cancellationToken);
            response.EnsureSuccessStatusCode();

            await using var stream = await response.Content.ReadAsStreamAsync(cancellationToken);
            var parsed = await FeedReader.ReadFromStreamAsync(stream, cancellationToken);

            return parsed
                .Items.Select(item => ToArticle(feed.Name, item, parsed.LastUpdatedDate))
                .OfType<BitcoinNewsArticle>()
                .ToList();
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            logger.LogWarning(
                "Could not read the {Source} feed ({ExceptionType})",
                feed.Name,
                ex.GetType().Name
            );
            return [];
        }
    }

    private static BitcoinNewsArticle? ToArticle(
        string source,
        FeedItem item,
        DateTime? feedUpdatedAt
    )
    {
        if (string.IsNullOrWhiteSpace(item.Title))
            return null;

        if (
            !Uri.TryCreate(item.Link?.Trim(), UriKind.Absolute, out var link)
            || (link.Scheme != Uri.UriSchemeHttp && link.Scheme != Uri.UriSchemeHttps)
        )
            return null;

        return new BitcoinNewsArticle(
            item.Title,
            link.ToString(),
            source,
            ToPublishedAt(item.PublishingDate ?? feedUpdatedAt),
            RssText.Summarize(item.Description)
        );
    }

    /// <summary>
    /// Feed dates arrive with any <see cref="DateTimeKind"/>; the API always
    /// reports UTC, and an unspecified date is read as UTC rather than local
    /// time so the order is stable across time zones.
    /// </summary>
    private static DateTimeOffset ToPublishedAt(DateTime? publishedAt) => publishedAt switch
    {
        null => DateTimeOffset.UtcNow,
        { Kind: DateTimeKind.Local } local => new DateTimeOffset(local),
        { Kind: DateTimeKind.Utc } utc => new DateTimeOffset(utc),
        var unspecified => new DateTimeOffset(
            DateTime.SpecifyKind(unspecified.Value, DateTimeKind.Utc)
        ),
    };

    /// <summary>
    /// The cached shape. The domain model has no setters, so articles are rebuilt
    /// after deserialization instead of being persisted as-is.
    /// </summary>
    private sealed record CachedNewsFeed(CachedArticle[] Articles)
    {
        public static CachedNewsFeed From(IEnumerable<BitcoinNewsArticle> articles) =>
            new(
                articles
                    .Select(article => new CachedArticle(
                        article.Title,
                        article.Url,
                        article.Source,
                        article.PublishedAt,
                        article.Summary
                    ))
                    .ToArray()
            );

        public IReadOnlyList<BitcoinNewsArticle> ToArticles() =>
            Articles.Select(article => new BitcoinNewsArticle(
                    article.Title,
                    article.Url,
                    article.Source,
                    article.PublishedAt,
                    article.Summary
                ))
                .ToList();
    }

    private sealed record CachedArticle(
        string Title,
        string Url,
        string Source,
        DateTimeOffset PublishedAt,
        string? Summary
    );
}
