/// One reduction of the bitcoin block subsidy, the only supply event written
/// into the protocol.
///
/// The schedule is a property of Bitcoin itself, not of the portfolio: every
/// node enforces the same 210,000-block interval, so these rows are facts the
/// client can state without asking the API for them. The only figures fetched
/// from the instance are the prices on and after each date.
class Halving {
  /// The day the subsidy dropped. For the upcoming halving this is the
  /// estimate shown in the UI, not a mined timestamp.
  final DateTime date;

  /// Height of the first block mined at the reduced subsidy.
  final int blockHeight;

  /// Subsidy paid per block before this halving, in BTC.
  final double rewardBefore;

  /// Subsidy paid per block from this halving on, in BTC.
  final double rewardAfter;

  /// True for the halving that has not happened yet. An estimated epoch has no
  /// historical prices and must never be presented as if it had.
  final bool estimated;

  const Halving({
    required this.date,
    required this.blockHeight,
    required this.rewardBefore,
    required this.rewardAfter,
    this.estimated = false,
  });

  /// The date a year later, used for the "12 months later" price column.
  DateTime get oneYearLater =>
      DateTime.utc(date.year + 1, date.month, date.day);
}

/// The four mined halvings plus the estimated fifth, shared by the insights
/// page and its tests.
abstract final class HalvingCycle {
  /// Blocks between two halvings. Fixed in the protocol.
  static const int intervalBlocks = 210000;

  /// Every halving from the first one on, in order. The last entry is the
  /// estimated upcoming halving.
  ///
  /// Dates are the UTC day the subsidy changed; the first four are mined facts.
  /// A `DateTime` is not const-constructible, so the list is built once.
  static final List<Halving> schedule = List.unmodifiable([
    Halving(
      date: DateTime.utc(2012, 11, 28),
      blockHeight: 210000,
      rewardBefore: 50,
      rewardAfter: 25,
    ),
    Halving(
      date: DateTime.utc(2016, 7, 9),
      blockHeight: 420000,
      rewardBefore: 25,
      rewardAfter: 12.5,
    ),
    Halving(
      date: DateTime.utc(2020, 5, 11),
      blockHeight: 630000,
      rewardBefore: 12.5,
      rewardAfter: 6.25,
    ),
    Halving(
      date: DateTime.utc(2024, 4, 20),
      blockHeight: 840000,
      rewardBefore: 6.25,
      rewardAfter: 3.125,
    ),
    Halving(
      date: DateTime.utc(2028, 4, 1),
      blockHeight: 1050000,
      rewardBefore: 3.125,
      rewardAfter: 1.5625,
      estimated: true,
    ),
  ]);

  /// The halvings that already happened, oldest first.
  static List<Halving> get completed =>
      schedule.where((halving) => !halving.estimated).toList();

  /// The next subsidy reduction.
  static Halving get next => schedule.last;
}
