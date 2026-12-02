/// Which stretch of the fear and greed scale a reading sits on.
///
/// The server decides the band from the score, so the cuts live in one place;
/// this enum only gives the client something to name and colour. Names and
/// values mirror `MarketSentimentBand` in the API contract.
enum MarketSentimentBand {
  extremeFear(0),
  fear(1),
  neutral(2),
  greed(3),
  extremeGreed(4);

  final int value;

  const MarketSentimentBand(this.value);

  /// True when the market leans towards buying.
  bool get isGreed => this == greed || this == extremeGreed;

  /// True when the market leans towards selling.
  bool get isFear => this == fear || this == extremeFear;

  /// Maps the contract value, falling back to [neutral] for anything the
  /// server might add later rather than crashing the card.
  static MarketSentimentBand fromValue(int? value) => values.firstWhere(
    (band) => band.value == value,
    orElse: () => MarketSentimentBand.neutral,
  );

  /// The band a score falls into, used only when the payload omits the band.
  /// Kept in step with `MarketSentimentReading.BandFor` on the server.
  static MarketSentimentBand forScore(int score) {
    if (score <= 24) return MarketSentimentBand.extremeFear;
    if (score <= 44) return MarketSentimentBand.fear;
    if (score <= 55) return MarketSentimentBand.neutral;
    if (score <= 75) return MarketSentimentBand.greed;
    return MarketSentimentBand.extremeGreed;
  }
}

/// The Crypto Fear & Greed Index reading the API has cached.
///
/// The score is published by alternative.me, not measured by this instance, so
/// the reading carries its source timestamps. [value] is null when the index
/// could not be reached; the card then explains that instead of drawing a gauge
/// at zero.
class MarketSentiment {
  /// The score, 0 (extreme fear) to 100 (extreme greed), or null when no
  /// reading is cached.
  final int? value;

  /// The band [value] falls into.
  final MarketSentimentBand band;

  /// When the publisher measured this reading.
  final DateTime? updatedAt;

  const MarketSentiment({
    required this.value,
    required this.band,
    this.updatedAt,
  });

  /// Nothing is cached: the card explains why instead of drawing a gauge at
  /// zero.
  const MarketSentiment.empty()
    : value = null,
      band = MarketSentimentBand.neutral,
      updatedAt = null;

  factory MarketSentiment.fromJson(Map<String, dynamic> json) {
    final rawValue = json['value'];
    final score = rawValue is int
        ? rawValue
        : int.tryParse(rawValue?.toString() ?? '');

    if (score == null) return const MarketSentiment.empty();

    final band = json['band'] is int
        ? MarketSentimentBand.fromValue(json['band'] as int)
        : MarketSentimentBand.forScore(score);

    return MarketSentiment(
      value: score,
      band: band,
      updatedAt: _date(json['updatedAt']),
    );
  }

  static DateTime? _date(Object? raw) =>
      raw is String ? DateTime.tryParse(raw)?.toLocal() : null;
}
