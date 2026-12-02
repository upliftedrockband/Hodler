namespace Hodler.Domain.BitcoinNews.Models;

/// <summary>
/// One headline from a Bitcoin publication.
///
/// Only the fields a reader needs are kept: the headline, where to read it, who
/// published it and when. The body is reduced to a short plain-text summary by
/// the feed reader, because Hodler does not rehost articles and the client must
/// not have to render third-party HTML.
/// </summary>
public sealed class BitcoinNewsArticle
{
    /// <summary>The headline, without surrounding whitespace.</summary>
    public string Title { get; }

    /// <summary>Absolute URL of the article on the publisher's site.</summary>
    public string Url { get; }

    /// <summary>The publication the headline came from, e.g. "Cointelegraph".</summary>
    public string Source { get; }

    /// <summary>When the publisher says the article was published.</summary>
    public DateTimeOffset PublishedAt { get; }

    /// <summary>Plain-text summary, or <c>null</c> when the feed carried none.</summary>
    public string? Summary { get; }

    public BitcoinNewsArticle(
        string title,
        string url,
        string source,
        DateTimeOffset publishedAt,
        string? summary = null
    )
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(title);
        ArgumentException.ThrowIfNullOrWhiteSpace(url);
        ArgumentException.ThrowIfNullOrWhiteSpace(source);

        Title = title.Trim();
        Url = url.Trim();
        Source = source.Trim();
        PublishedAt = publishedAt;
        Summary = string.IsNullOrWhiteSpace(summary) ? null : summary.Trim();
    }
}
