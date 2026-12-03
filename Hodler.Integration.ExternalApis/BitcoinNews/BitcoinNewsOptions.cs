using System.ComponentModel.DataAnnotations;

namespace Hodler.Integration.ExternalApis.BitcoinNews;

/// <summary>
/// Configuration for the Bitcoin RSS feeds the instance follows.
/// </summary>
public sealed class BitcoinNewsOptions
{
    /// <summary>The configuration section this class binds to.</summary>
    public const string SectionName = "BitcoinNews";

    /// <summary>
    /// The feeds to merge, newest first. Each entry carries the display name the
    /// client shows, so a source is never guessed from a feed's own title. The
    /// shipped <c>appsettings.json</c> lists Cointelegraph's bitcoin tag and
    /// Bitcoin Magazine; an empty list fails startup validation instead of
    /// leaving an instance with a silently empty news card.
    /// </summary>
    [Required]
    [MinLength(1)]
    public FeedOptions[] Feeds { get; init; } = [];

    /// <summary>
    /// How many headlines the cached list keeps after merging the feeds.
    /// </summary>
    [Range(1, 200)]
    public int MaxArticles { get; init; } = 30;

    /// <summary>
    /// How often the background service re-reads the feeds. Publishers update far
    /// less often than this; the interval only bounds how stale a headline can be.
    /// </summary>
    [Range(1, 1440)]
    public int RefreshIntervalMinutes { get; init; } = 12;

    /// <summary>
    /// How long the merged list stays cached. Longer than the refresh interval so
    /// the background refresh, not a page view, is what pays for the feed calls.
    /// </summary>
    [Range(1, 1440)]
    public int CacheMinutes { get; init; } = 30;

    /// <summary>The cached list's lifetime.</summary>
    public TimeSpan CacheDuration => TimeSpan.FromMinutes(CacheMinutes);
}

/// <summary>One RSS feed and the name its headlines are attributed to.</summary>
public sealed class FeedOptions
{
    /// <summary>Publication name shown on each headline.</summary>
    [Required]
    [MinLength(1)]
    public string Name { get; init; } = string.Empty;

    /// <summary>Absolute URL of the RSS or Atom feed.</summary>
    [Required]
    [MinLength(1)]
    public string Url { get; init; } = string.Empty;
}
