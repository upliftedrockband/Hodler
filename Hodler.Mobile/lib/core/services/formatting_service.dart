import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class FormattingService {
  static String shorten(String value, {int start = 6, int end = 4}) {
    if (value.length <= start + end + 3) return value;
    return '${value.substring(0, start)}...${value.substring(value.length - end)}';
  }

  static Future<void> copyToClipboard(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
  }

  static String bitcoinAmount(double amount,
          {int fractionDigits = 8, bool showSymbol = true}) =>
      '${showSymbol ? '₿' : ''}${amount.toStringAsFixed(fractionDigits)}';

  static String colorToHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
  }

  /// Parses a stored `#RRGGBB`/`#AARRGGBB` avatar colour, falling back to the
  /// theme's Bitcoin orange when the stored value is missing or malformed.
  static Color hexToColor(String value, {Color fallback = const Color(0xFFFC9E30)}) {
    final hex = value.trim().replaceFirst('#', '');
    final normalized = hex.length == 6 ? 'FF$hex' : hex;
    final parsed = int.tryParse(normalized, radix: 16);
    if (parsed == null || normalized.length != 8) return fallback;
    return Color(parsed);
  }

  static String formatDate(DateTime dateTime, Locale locale) {
    return DateFormat.yMMMd(locale.toString()).format(dateTime);
  }

  static String formatDateTime(DateTime dateTime, Locale locale) {
    return DateFormat.yMMMd(locale.toString()).add_Hm().format(dateTime);
  }

  static String formatTime(DateTime dateTime, Locale locale) {
    return DateFormat.jm(locale.toString()).format(dateTime);
  }

  static String formatChartDate(DateTime dateTime, Locale locale) {
    return DateFormat('MMM d, y', locale.toString()).format(dateTime);
  }

  static String formatLastSynced(DateTime? lastSynced) {
    if (lastSynced == null) {
      return 'Last Synced: Never';
    }
    return 'Last Synced: ${DateFormat.yMMMd().add_Hm().format(lastSynced)}';
  }

  static String? formatLastSyncedLocalized(
      DateTime? lastSynced, Locale locale) {
    if (lastSynced == null) {
      return null;
    }
    return formatDateTime(lastSynced, locale);
  }
}
