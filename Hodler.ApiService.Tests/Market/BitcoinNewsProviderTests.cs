using System.Net;
using System.Text;
using Hodler.ApiService.Tests.Caching;
using Hodler.Integration.ExternalApis.BitcoinNews;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Tests.Market;

public class BitcoinNewsProviderTests
{
    private const string CointelegraphFeed =
        """
        <?xml version="1.0" encoding="utf-8"?>
        <rss version="2.0">
          <channel>
            <title>Cointelegraph.com News</title>
            <item>
              <title>Older Cointelegraph story</title>
              <link>https://cointelegraph.example/older</link>
              <pubDate>Mon, 01 Dec 2025 10:00:00 GMT</pubDate>
              <description>&lt;p&gt;An &lt;b&gt;older&lt;/b&gt; story.&lt;/p&gt;</description>
            </item>
            <item>
              <title>Syndicated story</title>
              <link>https://shared.example/story</link>
              <pubDate>Tue, 02 Dec 2025 10:00:00 GMT</pubDate>
              <description>Older copy.</description>
            </item>
          </channel>
        </rss>
        """;

    private const string BitcoinMagazineFeed =
        """
        <?xml version="1.0" encoding="utf-8"?>
        <rss version="2.0">
          <channel>
            <title>Bitcoin Magazine</title>
            <item>
              <title>Syndicated story</title>
              <link>https://shared.example/story</link>
              <pubDate>Tue, 02 Dec 2025 12:00:00 GMT</pubDate>
              <description>Newer copy.</description>
            </item>
            <item>
              <title>Newest Bitcoin Magazine story</title>
              <link>https://bitcoinmagazine.example/newest</link>
              <pubDate>Tue, 02 Dec 2025 11:00:00 GMT</pubDate>
              <description></description>
            </item>
          </channel>
        </rss>
        """;

    private static readonly FeedOptions Cointelegraph = new()
    {
        Name = "Cointelegraph",
        Url = "https://cointelegraph.example/rss",
    };

    private static readonly FeedOptions BitcoinMagazine = new()
    {
        Name = "Bitcoin Magazine",
        Url = "https://bitcoinmagazine.example/feed",
    };

    [Fact]
    public async Task GetLatestAsync_MergesDeduplicatesAndSortsTheFeeds()
    {
        var handler = Handler(
            (Cointelegraph.Url, CointelegraphFeed),
            (BitcoinMagazine.Url, BitcoinMagazineFeed)
        );
        var sut = CreateProvider(handler, new RecordingDistributedCache(), maxArticles: 30);

        var articles = await sut.GetLatestAsync();

        Assert.Equal(3, articles.Count);
        Assert.Equal("Syndicated story", articles[0].Title);
        Assert.Equal("Bitcoin Magazine", articles[0].Source);
        Assert.Equal("Newer copy.", articles[0].Summary);
        Assert.Equal("Newest Bitcoin Magazine story", articles[1].Title);
        Assert.Equal("Older Cointelegraph story", articles[2].Title);
        Assert.Equal("An older story.", articles[2].Summary);
    }

    [Fact]
    public async Task GetLatestAsync_CapsTheMergedList()
    {
        var handler = Handler(
            (Cointelegraph.Url, CointelegraphFeed),
            (BitcoinMagazine.Url, BitcoinMagazineFeed)
        );
        var sut = CreateProvider(handler, new RecordingDistributedCache(), maxArticles: 2);

        var articles = await sut.GetLatestAsync();

        Assert.Equal(2, articles.Count);
        Assert.Equal("Syndicated story", articles[0].Title);
        Assert.Equal("Newest Bitcoin Magazine story", articles[1].Title);
    }

    [Fact]
    public async Task GetLatestAsync_WhenOneFeedFails_ReturnsTheOtherFeed()
    {
        var handler = Handler((BitcoinMagazine.Url, BitcoinMagazineFeed));
        var sut = CreateProvider(handler, new RecordingDistributedCache(), maxArticles: 30);

        var articles = await sut.GetLatestAsync();

        Assert.Equal(2, articles.Count);
        Assert.All(articles, article => Assert.Equal("Bitcoin Magazine", article.Source));
    }

    [Fact]
    public async Task GetLatestAsync_WhenCached_DoesNotReadTheFeedsAgain()
    {
        var handler = Handler(
            (Cointelegraph.Url, CointelegraphFeed),
            (BitcoinMagazine.Url, BitcoinMagazineFeed)
        );
        var sut = CreateProvider(handler, new RecordingDistributedCache(), maxArticles: 30);

        await sut.GetLatestAsync();
        var articles = await sut.GetLatestAsync();

        Assert.Equal(3, articles.Count);
        Assert.Equal(2, handler.RequestCount);
    }

    [Fact]
    public async Task GetLatestAsync_WhenEveryFeedFails_ReturnsAnEmptyListAndCachesNothing()
    {
        var handler = Handler();
        var cache = new RecordingDistributedCache();
        var sut = CreateProvider(handler, cache, maxArticles: 30);

        var articles = await sut.GetLatestAsync();

        Assert.Empty(articles);
        Assert.Equal(0, cache.WriteCount);
    }

    private static BitcoinNewsProvider CreateProvider(
        HttpMessageHandler handler,
        IDistributedCache cache,
        int maxArticles
    ) =>
        new(
            new StubHttpClientFactory(handler),
            cache,
            Options.Create(
                new BitcoinNewsOptions
                {
                    Feeds = [Cointelegraph, BitcoinMagazine],
                    MaxArticles = maxArticles,
                    RefreshIntervalMinutes = 12,
                    CacheMinutes = 30,
                }
            ),
            NullLogger<BitcoinNewsProvider>.Instance
        );

    private static RoutingHttpMessageHandler Handler(
        params (string Url, string Body)[] feeds
    ) => new(feeds.ToDictionary(feed => feed.Url, feed => feed.Body));

    private sealed class StubHttpClientFactory(HttpMessageHandler handler) : IHttpClientFactory
    {
        public HttpClient CreateClient(string name) => new(handler, disposeHandler: false);
    }

    private sealed class RoutingHttpMessageHandler(Dictionary<string, string> feeds)
        : HttpMessageHandler
    {
        public int RequestCount { get; private set; }

        protected override Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request,
            CancellationToken cancellationToken
        )
        {
            RequestCount++;

            var url = request.RequestUri?.ToString() ?? string.Empty;

            if (!feeds.TryGetValue(url, out var body))
            {
                return Task.FromResult(
                    new HttpResponseMessage(HttpStatusCode.ServiceUnavailable)
                );
            }

            return Task.FromResult(
                new HttpResponseMessage(HttpStatusCode.OK)
                {
                    Content = new StringContent(body, Encoding.UTF8, "application/rss+xml"),
                }
            );
        }
    }
}
