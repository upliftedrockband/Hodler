import 'package:dio/dio.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/features/insights/domain/bitcoin_news.dart';
import 'package:hodler/features/insights/domain/bitcoin_price_point.dart';
import 'package:hodler/features/insights/domain/halving_cycle.dart';
import 'package:hodler/features/insights/domain/market_context.dart';
import 'package:hodler/features/insights/domain/market_sentiment.dart';
import 'package:hodler/features/transactions/data/transaction_service.dart';

/// The two stored closes the halving card shows for one past halving.
class HalvingPrices {
  final Halving halving;

  /// Daily close on the day the subsidy dropped.
  final FiatAmountDto? onHalvingDay;

  /// Daily close twelve months after that day.
  final FiatAmountDto? oneYearLater;

  /// The move between the two closes, or null when either is missing.
  final double? changePercentage;

  const HalvingPrices({
    required this.halving,
    this.onHalvingDay,
    this.oneYearLater,
    this.changePercentage,
  });
}

/// Reads the market history the insights page needs from the instance.
///
/// Prices always come from the API's stored daily closes; the insights page
/// never invents a series, a forecast or a third-party feed. Missing closes are
/// reported as null so the UI can say "unavailable" instead of showing zero.
class InsightsService {
  final TransactionService _transactionService;
  final Dio _dio;

  InsightsService(this._transactionService, this._dio);

  static const String marketFeedsPath = '/api/Market/feeds';

  /// Whether the instance fetches headlines and the fear and greed index at
  /// all. An administrator (or a node package) can switch the third-party
  /// feeds off; the page then leaves both cards out instead of showing them
  /// as permanently unavailable.
  ///
  /// Anything but an explicit `false` (an older server without the route, a
  /// network error) keeps the cards, which then report their own state.
  Future<bool> marketFeedsEnabled() async {
    try {
      final response = await _dio.get(marketFeedsPath);
      final data = response.data;
      if (data is Map) {
        final enabled = data['enabled'] ?? data['Enabled'];
        if (enabled is bool) return enabled;
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  /// The fear and greed reading the API has cached from alternative.me.
  ///
  /// A failed or empty response comes back unavailable rather than throwing: the
  /// card then explains that the index could not be reached instead of the page
  /// failing as a whole.
  Future<MarketSentiment> marketSentiment() async {
    try {
      final response = await _dio.get('/api/Market/sentiment');
      if (response.statusCode == 200 && response.data is Map) {
        return MarketSentiment.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
      return const MarketSentiment.empty();
    } on Exception {
      return const MarketSentiment.empty();
    }
  }

  /// The newest headlines from the Bitcoin feeds the instance follows.
  ///
  /// The API merges and caches the feeds, so this is one cheap request. An empty
  /// list means no feed could be read; the card renders an empty state.
  Future<List<BitcoinNewsArticle>> bitcoinNews() async {
    try {
      final response = await _dio.get('/api/Market/news');
      if (response.statusCode != 200 || response.data is! Map) return const [];

      final articles = (response.data as Map)['articles'];
      if (articles is! List) return const [];

      return articles
          .whereType<Map>()
          .map(
            (article) =>
                BitcoinNewsArticle.fromJson(Map<String, dynamic>.from(article)),
          )
          .whereType<BitcoinNewsArticle>()
          .toList(growable: false);
    } on Exception {
      return const [];
    }
  }

  /// The close for [date], or null when the instance has no price for it.
  Future<FiatAmountDto?> priceAt({
    required DateTime date,
    required FiatCurrency currency,
  }) async {
    final result = await _transactionService.getBitcoinPriceAtDate(
      date: date,
      fiatCurrency: currency,
    );
    // dartz Either: Left is success in this codebase.
    return result.fold((price) => price, (_) => null);
  }

  /// The one-week, one-month and one-year moves around [currentPrice].
  ///
  /// The three closes are fetched concurrently because each is an independent
  /// point lookup, not a series.
  Future<MarketContext> marketContext({
    required double? currentPrice,
    required FiatCurrency currency,
    DateTime? today,
  }) async {
    final reference = today ?? DateTime.now();
    final prices = await Future.wait([
      priceAt(date: _daysBefore(reference, 7), currency: currency),
      priceAt(date: _daysBefore(reference, 30), currency: currency),
      priceAt(date: _daysBefore(reference, 365), currency: currency),
    ]);

    return MarketContext.fromPrices(
      current: currentPrice,
      sevenDaysAgo: prices[0]?.amount,
      thirtyDaysAgo: prices[1]?.amount,
      oneYearAgo: prices[2]?.amount,
    );
  }

  /// The stored daily closes between two days, oldest first.
  ///
  /// The API accepts at most [maxDaysPerRequest] days per call, so a longer
  /// window (2Y, 3Y, Max) is read as adjacent chunks in parallel and merged
  /// here. The chart still asks for one window and draws one series. A failed
  /// chunk empties the whole series rather than leaving a silent hole in the
  /// line, so the card says the history is unavailable instead of drawing a
  /// gap as if the price had not moved.
  Future<List<BitcoinPricePoint>> priceHistory({
    required DateTime from,
    required DateTime to,
    required FiatCurrency currency,
  }) async {
    if (to.isBefore(from)) return const [];

    try {
      final pages = await Future.wait([
        for (final window in _windows(from, to))
          _priceHistoryPage(from: window.$1, to: window.$2, currency: currency),
      ]);

      final byDate = <DateTime, BitcoinPricePoint>{};
      for (final page in pages) {
        for (final point in page) {
          byDate[point.date] = point;
        }
      }
      final points = byDate.values.toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      return points;
    } on Exception {
      return const [];
    }
  }

  /// The API rejects a window whose ends are [maxDaysPerRequest] or more days
  /// apart; the chunks stop one day short and the next starts the following
  /// day, so the merged series has neither a hole nor an overlapping point.
  static const int maxDaysPerRequest = 399;

  /// The contiguous day windows covering `from`..`to`, oldest first.
  ///
  /// Days are normalised to midnight UTC so a daylight-saving shift cannot make
  /// a chunk one hour longer than the request limit.
  List<(DateTime, DateTime)> _windows(DateTime from, DateTime to) {
    final end = DateTime.utc(to.year, to.month, to.day);
    var start = DateTime.utc(from.year, from.month, from.day);
    final windows = <(DateTime, DateTime)>[];
    while (!start.isAfter(end)) {
      final candidate = start.add(const Duration(days: maxDaysPerRequest));
      final windowEnd = candidate.isAfter(end) ? end : candidate;
      windows.add((start, windowEnd));
      start = windowEnd.add(const Duration(days: 1));
    }
    return windows;
  }

  /// One request's worth of closes; the caller merges the pages.
  Future<List<BitcoinPricePoint>> _priceHistoryPage({
    required DateTime from,
    required DateTime to,
    required FiatCurrency currency,
  }) async {
    final response = await _dio.get(
      '/api/Portfolio/bitcoinPriceHistory',
      queryParameters: {
        'from': _isoDate(from),
        'to': _isoDate(to),
        'currency': currency.value,
      },
    );
    if (response.statusCode != 200 || response.data is! List) {
      // Bubble up so the caller can report the whole series as unavailable
      // instead of drawing a line that silently skips this stretch.
      throw const FormatException('Price history is unavailable.');
    }

    final points = <BitcoinPricePoint>[];
    for (final item in (response.data as List).whereType<Map>()) {
      final point = _pricePoint(item);
      if (point != null) points.add(point);
    }
    points.sort((a, b) => a.date.compareTo(b.date));
    return points;
  }

  /// The closes around every completed halving, in schedule order.
  ///
  /// Two lookups per halving are issued at once; a failure only empties that
  /// one cell, so a gap in the instance's history cannot break the row.
  Future<List<HalvingPrices>> halvingHistory({
    required FiatCurrency currency,
  }) async {
    final halvings = HalvingCycle.completed;
    final dates = [
      for (final halving in halvings) ...[halving.date, halving.oneYearLater],
    ];
    final prices = await Future.wait(
      dates.map((date) => priceAt(date: date, currency: currency)),
    );

    return List.generate(halvings.length, (index) {
      final onHalvingDay = prices[index * 2];
      final oneYearLater = prices[index * 2 + 1];
      return HalvingPrices(
        halving: halvings[index],
        onHalvingDay: onHalvingDay,
        oneYearLater: oneYearLater,
        changePercentage: MarketContext.percentChange(
          oneYearLater?.amount,
          onHalvingDay?.amount,
        ),
      );
    });
  }

  DateTime _daysBefore(DateTime date, int days) =>
      date.subtract(Duration(days: days));

  /// One history item, or null when the API sent a date or price the card
  /// cannot place on the chart.
  BitcoinPricePoint? _pricePoint(Map<dynamic, dynamic> json) {
    final rawDate = json['date'];
    final rawPrice = json['price'];
    if (rawDate is! String || rawPrice is! Map) return null;

    final date = DateTime.tryParse(rawDate);
    if (date == null) return null;

    final price = FiatAmountDto.fromJson(
      Map<String, dynamic>.from(rawPrice),
    ).amount;
    if (price <= 0) return null;

    return BitcoinPricePoint(date: date, price: price);
  }

  /// `2026-12-02`, the ISO day the history endpoint expects.
  String _isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
