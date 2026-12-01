import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/features/insights/domain/halving_cycle.dart';
import 'package:hodler/features/insights/domain/market_context.dart';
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

  InsightsService(this._transactionService);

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
    required double currentPrice,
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

  /// The closes around every completed halving, in schedule order.
  ///
  /// Two lookups per halving are issued at once; a failure only empties that
  /// one cell, so a gap in the instance's history cannot break the row.
  Future<List<HalvingPrices>> halvingHistory({
    required FiatCurrency currency,
  }) async {
    final halvings = HalvingCycle.completed;
    final dates = [
      for (final halving in halvings) ...[
        halving.date,
        halving.oneYearLater,
      ],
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
}
