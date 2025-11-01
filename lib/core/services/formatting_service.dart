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
  
  static String bitcoinAmount(double amount) =>
      '₿ ${amount.toStringAsFixed(8)}';

  /// Converts a Color to a hex string (e.g., #RRGGBB)
  static String colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  /// Formats a nullable DateTime as 'Last Synced: <formatted date>' or 'Last Synced: Never'
  static String formatLastSynced(DateTime? lastSynced) {
    if (lastSynced == null) {
      return 'Last Synced: Never';
    }
    return 'Last Synced: ${DateFormat.yMMMd().add_Hm().format(lastSynced)}';
  }
}
