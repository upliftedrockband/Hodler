namespace Hodler.Contracts.BitcoinNews;

/// <summary>
/// One headline from a Bitcoin publication. The summary is plain text: the
/// client renders it directly and never parses feed markup.
/// </summary>
public class BitcoinNewsArticleDto
{
    public string Title { get; set; } = string.Empty;

    /// <summary>Absolute URL of the article on the publisher's site.</summary>
    public string Url { get; set; } = string.Empty;

    /// <summary>The publication the headline came from.</summary>
    public string Source { get; set; } = string.Empty;

    /// <summary>When the publisher says the article was published, in UTC.</summary>
    public DateTimeOffset PublishedAt { get; set; }

    /// <summary>Plain-text summary, or null when the feed carried none.</summary>
    public string? Summary { get; set; }
}

/// <summary>The merged, newest-first headlines from the instance's Bitcoin feeds.</summary>
public class BitcoinNewsDto
{
    public List<BitcoinNewsArticleDto> Articles { get; set; } = [];
}
