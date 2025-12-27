import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class FormattingService {
  /// Shortens a string (e.g., address or hash) to the format: start...end
  static String shorten(String value, {int start = 6, int end = 4}) {
    if (value.length <= start + end + 3) return value;
    return '${value.substring(0, start)}...${value.substring(value.length - end)}';
  }

  /// Copies the given text to the clipboard
  static Future<void> copyToClipboard(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
  }

  static String bitcoinAmount(double amount, {int fractionDigits = 8}) =>
      '₿ ${amount.toStringAsFixed(fractionDigits)}';

  /// Converts a Color to a hex string (e.g., #RRGGBB)
  static String colorToHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
  }

  /// Formats a DateTime with locale-aware formatting (e.g., 'Jan 15, 2025')
  static String formatDate(DateTime dateTime, Locale locale) {
    return DateFormat.yMMMd(locale.toString()).format(dateTime);
  }

  /// Formats a DateTime with locale-aware date and time (e.g., 'Jan 15, 2025 3:45 PM')
  static String formatDateTime(DateTime dateTime, Locale locale) {
    return DateFormat.yMMMd(locale.toString()).add_Hm().format(dateTime);
  }

  /// Formats time only with locale-aware formatting (e.g., '3:45 PM' or '15:45')
  static String formatTime(DateTime dateTime, Locale locale) {
    return DateFormat.jm(locale.toString()).format(dateTime);
  }

  /// Formats a date for charts (e.g., 'MMM d, y')
  static String formatChartDate(DateTime dateTime, Locale locale) {
    return DateFormat('MMM d, y', locale.toString()).format(dateTime);
  }

  /// Formats a nullable DateTime as 'Last Synced: <formatted date>' or 'Last Synced: Never'
  /// @deprecated Use formatLastSyncedLocalized instead
  static String formatLastSynced(DateTime? lastSynced) {
    if (lastSynced == null) {
      return 'Last Synced: Never';
    }
    return 'Last Synced: ${DateFormat.yMMMd().add_Hm().format(lastSynced)}';
  }

  /// Formats a nullable DateTime with locale-aware formatting
  /// Returns the formatted date-time string, or null if lastSynced is null
  static String? formatLastSyncedLocalized(
      DateTime? lastSynced, Locale locale) {
    if (lastSynced == null) {
      return null;
    }
    return formatDateTime(lastSynced, locale);
  }
}
