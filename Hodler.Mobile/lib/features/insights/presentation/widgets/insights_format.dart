import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:intl/intl.dart';

/// Number shapes used across the insights page.
///
/// The page mixes public market figures with the user's own money, so the
/// formatting lives here instead of being repeated per card: fiat keeps its
/// currency symbol, bitcoin keeps its glyph and four decimals, and every
/// unknown value renders as an en dash rather than a zero.
abstract final class InsightsFormat {
  static const String _unknown = '\u2014';

  /// `€12,345.60`, compacted past a million by [FiatAmountDto].
  static String fiat(double amount, FiatCurrency currency) =>
      FiatAmountDto(amount: amount, fiatCurrency: currency).toString();

  /// A fiat figure with an explicit gain/loss sign, for comparisons.
  static String signedFiat(double amount, FiatCurrency currency) {
    final sign = amount > 0 ? '+' : amount < 0 ? '-' : '';
    return '$sign${fiat(amount.abs(), currency)}';
  }

  /// A stored close, or an en dash when the instance has no price for it.
  static String priceOrUnknown(double? amount, FiatCurrency currency) =>
      amount == null ? _unknown : fiat(amount, currency);

  /// `+12.4%`, `-3.1%` or an en dash when unknown. Big moves drop the decimal so
  /// the halving rows stay readable (`+8,271%`, not `+8271.0%`).
  static String percentOrUnknown(double? value) {
    if (value == null) return _unknown;
    final sign = value > 0 ? '+' : '';
    final magnitude = value.abs();
    final formatted = magnitude >= 100
        ? NumberFormat.decimalPattern().format(value.round())
        : value.toStringAsFixed(1);
    return '$sign$formatted%';
  }

  /// `₿0.4213`.
  static String bitcoin(double amount) =>
      FormattingService.bitcoinAmount(amount, fractionDigits: 4);

  /// Bitcoin rewritten as whole satoshis: 1 BTC = 100,000,000 sats.
  static String sats(double bitcoin) =>
      NumberFormat.decimalPattern().format((bitcoin * 100000000).round());

  /// Parses what the sats field accepts: digits with at most one separator.
  static double? parseBitcoin(String raw) {
    final cleaned = raw.replaceAll(',', '.').trim();
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }
}
