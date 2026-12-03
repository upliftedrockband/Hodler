using System.Net;
using System.Text;
using System.Text.RegularExpressions;

namespace Hodler.Integration.ExternalApis.BitcoinNews;

/// <summary>
/// Turns a feed item's HTML description into the plain-text summary the client
/// renders. Publishers send paragraphs, links, images and entities; the card
/// only needs a sentence, and untrusted HTML must never reach a widget.
/// </summary>
internal static partial class RssText
{
    private const int DefaultMaxLength = 220;

    [GeneratedRegex(@"<(script|style)\b[^>]*>.*?</\1>", RegexOptions.IgnoreCase | RegexOptions.Singleline)]
    private static partial Regex BlockElementRegex();

    [GeneratedRegex("<[^>]+>", RegexOptions.Singleline)]
    private static partial Regex TagRegex();

    [GeneratedRegex(@"\s+")]
    private static partial Regex WhitespaceRegex();

    /// <summary>
    /// Strips markup and entities, collapses whitespace and shortens the result
    /// at a word boundary. Returns <c>null</c> when nothing readable is left.
    /// </summary>
    public static string? Summarize(string? html, int maxLength = DefaultMaxLength)
    {
        if (string.IsNullOrWhiteSpace(html))
            return null;

        var withoutBlocks = BlockElementRegex().Replace(html, " ");
        var withoutTags = TagRegex().Replace(withoutBlocks, " ");
        var decoded = WebUtility.HtmlDecode(withoutTags);
        var collapsed = WhitespaceRegex().Replace(decoded, " ").Trim();

        if (collapsed.Length == 0)
            return null;

        if (collapsed.Length <= maxLength)
            return collapsed;

        var cut = collapsed.LastIndexOf(' ', Math.Min(maxLength, collapsed.Length - 1));

        if (cut <= 0)
            cut = maxLength;

        var builder = new StringBuilder(collapsed[..cut].TrimEnd());
        builder.Append('\u2026');
        return builder.ToString();
    }
}
