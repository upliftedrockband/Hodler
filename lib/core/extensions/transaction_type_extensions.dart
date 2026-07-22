import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';

class TransactionTypeStyle {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final Color ringColor;
  const TransactionTypeStyle({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.ringColor,
  });
}

extension TransactionTypeStyleExtension on TransactionType {
  TransactionTypeStyle getStyle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (this) {
      case TransactionType.sent:
        return TransactionTypeStyle(
          icon: Icons.arrow_upward_rounded,
          color: AppThemes.error,
          bgColor: AppThemes.error.withValues(alpha: 0.10),
          ringColor: AppThemes.error.withValues(alpha: 0.30),
        );
      case TransactionType.received:
        return TransactionTypeStyle(
          icon: Icons.arrow_downward_rounded,
          color: AppThemes.success,
          bgColor: AppThemes.success.withValues(alpha: 0.10),
          ringColor: AppThemes.success.withValues(alpha: 0.30),
        );
      case TransactionType.buy:
        return TransactionTypeStyle(
          icon: Icons.arrow_downward_rounded,
          color: AppThemes.success,
          bgColor: AppThemes.success.withValues(alpha: 0.10),
          ringColor: AppThemes.success.withValues(alpha: 0.30),
        );
      case TransactionType.sell:
        return TransactionTypeStyle(
          icon: Icons.arrow_upward_rounded,
          color: AppThemes.error,
          bgColor: AppThemes.error.withValues(alpha: 0.10),
          ringColor: AppThemes.error.withValues(alpha: 0.30),
        );
      case TransactionType.unknown:
        final c = isDark ? Colors.white24 : Colors.black26;
        return TransactionTypeStyle(
          icon: Icons.swap_horiz_rounded,
          color: c,
          bgColor: c.withValues(alpha: 0.15),
          ringColor: c.withValues(alpha: 0.25),
        );
    }
  }
}
