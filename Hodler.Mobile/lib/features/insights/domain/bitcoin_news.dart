/// One headline from a Bitcoin publication, as the API serves it.
///
/// The summary is plain text stripped of feed markup by the server, so the card
/// renders it directly and never parses HTML.
class BitcoinNewsArticle {
  final String title;

  /// Absolute URL of the article on the publisher's site.
  final String url;

  /// The publication the headline came from, e.g. "Cointelegraph".
  final String source;

  /// When the publisher says the article was published, or null when the feed
  /// did not carry a date.
  final DateTime? publishedAt;

  /// Plain-text summary, or null when the feed carried none.
  final String? summary;

  const BitcoinNewsArticle({
    required this.title,
    required this.url,
    required this.source,
    this.publishedAt,
    this.summary,
  });

  /// Reads one article, or returns null when the payload has no usable title or
  /// link — an unopenable row is worse than a missing one.
  static BitcoinNewsArticle? fromJson(Map<String, dynamic> json) {
    final title = json['title']?.toString().trim() ?? '';
    final url = json['url']?.toString().trim() ?? '';
    final source = json['source']?.toString().trim() ?? '';

    if (title.isEmpty || url.isEmpty) return null;

    final publishedAt = json['publishedAt'] is String
        ? DateTime.tryParse(json['publishedAt'] as String)?.toLocal()
        : null;
    final summary = json['summary']?.toString().trim();

    return BitcoinNewsArticle(
      title: title,
      url: url,
      source: source,
      publishedAt: publishedAt,
      summary: (summary == null || summary.isEmpty) ? null : summary,
    );
  }
}
