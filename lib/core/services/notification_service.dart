import 'package:flutter/material.dart';
import 'package:identity_demo/core/models/log_level.dart';

class NotificationService {
  void showSnackBar(BuildContext context, String message, [LogLevel? level]) {
    if (message.isEmpty) message = 'Something went wrong. Please try again.';
    if (ScaffoldMessenger.of(context).mounted) return;

    level ??= LogLevel.info;
    var textColor = level == LogLevel.info
        ? Theme.of(context).snackBarTheme.contentTextStyle?.color
        : Colors.white;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: textColor)),
        backgroundColor: getColorForLogLevel(context, level),
      ),
    );
  }

  getColorForLogLevel(BuildContext context, LogLevel level) {
    switch (level) {
      case LogLevel.success:
        return Theme.of(context).colorScheme.primary;
      case LogLevel.error:
        return Theme.of(context).colorScheme.error;
      default:
        return Theme.of(context).snackBarTheme.backgroundColor;
    }
  }

  void success(BuildContext context, String message) {
    showSnackBar(context, message, LogLevel.success);
  }

  void error(BuildContext context, String message) {
    showSnackBar(context, message, LogLevel.error);
  }

  void hideCurrentSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }
}
