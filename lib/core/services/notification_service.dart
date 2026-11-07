import 'package:flutter/material.dart';
import 'package:hodler/core/models/log_level.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

class NotificationService {
  void showSnackBar(BuildContext context, String message, [LogLevel? level]) {
    if (message.isEmpty) {
      message = AppLocalizations.of(context)!.genericErrorMessage;
    }
    level ??= LogLevel.info;
    final textColor = level == LogLevel.info
        ? Theme.of(context).snackBarTheme.contentTextStyle?.color
        : AppThemes.onAccent;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, style: TextStyle(color: textColor)),
          backgroundColor: getColorForLogLevel(context, level!),
          duration: const Duration(seconds: 5),
        ),
      );
    });
  }

  Color? getColorForLogLevel(BuildContext context, LogLevel level) {
    switch (level) {
      case LogLevel.success:
        return AppThemes.success;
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
