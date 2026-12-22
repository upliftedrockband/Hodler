/// How far the bitcoin price has moved over the three windows the insights
/// page reports.
///
/// Each figure compares the live price with one stored daily close, so the
/// page never charts a series it does not have. A missing close (a young
/// instance, or a date before the price history starts) is `null`, which the
/// UI renders as "unavailable" instead of inventing a value.
class MarketContext {
  /// Percentage change over the last seven days.
  final double? sevenDays;

  /// Percentage change over the last thirty days.
  final double? thirtyDays;

  /// Percentage change over the last year.
  final double? oneYear;

  const MarketContext({this.sevenDays, this.thirtyDays, this.oneYear});

  /// Builds the context from the live price and the three stored closes.
  factory MarketContext.fromPrices({
    double? current,
    double? sevenDaysAgo,
    double? thirtyDaysAgo,
    double? oneYearAgo,
  }) {
    return MarketContext(
      sevenDays: percentChange(current, sevenDaysAgo),
      thirtyDays: percentChange(current, thirtyDaysAgo),
      oneYear: percentChange(current, oneYearAgo),
    );
  }

  /// Nothing could be compared: every row shows "unavailable".
  bool get isEmpty => sevenDays == null && thirtyDays == null && oneYear == null;

  /// The percentage move from [past] to [current].
  ///
  /// Returns null when either side is unknown or when [past] is zero, which
  /// would make the ratio meaningless rather than infinite.
  static double? percentChange(double? current, double? past) {
    if (current == null || past == null || current <= 0 || past <= 0) return null;
    return (current - past) / past * 100;
  }
}
