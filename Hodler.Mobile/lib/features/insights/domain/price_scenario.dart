import 'dart:math' as math;

/// The price window the "your holdings at any price" slider offers.
///
/// The window always contains today's price and the user's average cost, so the
/// break-even point is reachable from the slider even when the portfolio is far
/// above or below its cost basis.
class ScenarioRange {
  final double min;
  final double max;

  const ScenarioRange({required this.min, required this.max});

  /// Builds the window around [currentPrice]: no lower than a quarter of the
  /// current price, and never below half the average cost.
  ///
  /// The upper edge reaches twice the current price, extended to just above the
  /// average cost when the portfolio is underwater, so the slider can still be
  /// dragged past break-even.
  static ScenarioRange around({
    required double currentPrice,
    double? averageCost,
  }) {
    final price = currentPrice > 0 ? currentPrice : 1.0;
    final cost = (averageCost ?? 0) > 0 ? averageCost! : price;
    final min = math.min(price * 0.25, cost * 0.5);
    final max = math.max(price * 2, cost * 1.1);
    return ScenarioRange(min: min, max: max);
  }

  /// Keeps [price] inside the window, used for the slider's starting value.
  double clamp(double price) => price.clamp(min, max);

  /// The slider position for [price], where 0 is [min] and 1 is [max].
  double fractionOf(double price) {
    if (max <= min) return 0;
    return (clamp(price) - min) / (max - min);
  }

  /// The price at [fraction] of the window.
  double priceAt(double fraction) {
    final position = fraction.clamp(0.0, 1.0);
    return min + (max - min) * position;
  }
}

/// The user's portfolio valued at a price they choose.
///
/// This is a calculator, not a forecast: it multiplies the holdings the API
/// reports by a hypothetical price and compares the result with the net amount
/// invested. Nothing here re-derives a reported figure.
class PriceScenario {
  /// Bitcoin held, from the portfolio summary.
  final double holdings;

  /// Fiat paid into the portfolio, from the portfolio summary.
  final double netInvested;

  const PriceScenario({required this.holdings, required this.netInvested});

  /// What the holdings would be worth at [price].
  double valueAt(double price) => holdings * price;

  /// The gain or loss at [price], positive when the value exceeds the cost.
  double resultAt(double price) => valueAt(price) - netInvested;

  /// The gain or loss as a percentage of what was invested, or null when no
  /// money has been put in yet (the ratio would be meaningless).
  double? resultPercentageAt(double price) {
    if (netInvested == 0) return null;
    return resultAt(price) / netInvested * 100;
  }

  /// The price at which the holdings would be worth exactly what was invested,
  /// or null when the portfolio holds nothing.
  double? get breakEvenPrice {
    if (holdings <= 0) return null;
    return netInvested / holdings;
  }
}
