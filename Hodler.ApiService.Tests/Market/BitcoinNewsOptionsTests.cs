using Hodler.Integration.ExternalApis.BitcoinNews;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Tests.Market;

/// <summary>
/// Pins the configuration contract the refresh service reads: the feed names
/// and URLs come from <c>BitcoinNews:Feeds</c>, and an invalid section fails
/// validation instead of silently falling back to the built-in defaults.
/// </summary>
public class BitcoinNewsOptionsTests
{
    [Fact]
    public void BindsTheConfiguredFeedsAndLimits()
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(
                new Dictionary<string, string?>
                {
                    ["BitcoinNews:Feeds:0:Name"] = "Cointelegraph",
                    ["BitcoinNews:Feeds:0:Url"] =
                        "https://cointelegraph.com/rss/tag/bitcoin",
                    ["BitcoinNews:Feeds:1:Name"] = "Bitcoin Magazine",
                    ["BitcoinNews:Feeds:1:Url"] = "https://bitcoinmagazine.com/feed",
                    ["BitcoinNews:MaxArticles"] = "25",
                    ["BitcoinNews:RefreshIntervalMinutes"] = "15",
                    ["BitcoinNews:CacheMinutes"] = "45",
                }
            )
            .Build();

        var options = Resolve(configuration);

        Assert.Equal(2, options.Feeds.Length);
        Assert.Equal("Cointelegraph", options.Feeds[0].Name);
        Assert.Equal("https://bitcoinmagazine.com/feed", options.Feeds[1].Url);
        Assert.Equal(25, options.MaxArticles);
        Assert.Equal(TimeSpan.FromMinutes(45), options.CacheDuration);
    }

    [Fact]
    public void RejectsAMissingFeedList()
    {
        var configuration = new ConfigurationBuilder().Build();

        Assert.Throws<OptionsValidationException>(() => Resolve(configuration));
    }

    [Fact]
    public void RejectsAnEmptyRefreshInterval()
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(
                new Dictionary<string, string?>
                {
                    ["BitcoinNews:RefreshIntervalMinutes"] = "0",
                }
            )
            .Build();

        Assert.Throws<OptionsValidationException>(() => Resolve(configuration));
    }

    private static BitcoinNewsOptions Resolve(IConfiguration configuration)
    {
        var services = new ServiceCollection();
        services
            .AddOptions<BitcoinNewsOptions>()
            .Bind(configuration.GetSection(BitcoinNewsOptions.SectionName))
            .ValidateDataAnnotations();

        using var provider = services.BuildServiceProvider();

        return provider.GetRequiredService<IOptions<BitcoinNewsOptions>>().Value;
    }
}
