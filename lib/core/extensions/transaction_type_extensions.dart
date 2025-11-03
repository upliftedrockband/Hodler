import 'package:flutter/material.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';

class TransactionTypeStyle {
  final IconData icon;
  final Color color;

  const TransactionTypeStyle({
    required this.icon,
    required this.color,
  });
}

extension TransactionTypeStyleExtension on TransactionType {
  TransactionTypeStyle getStyle(BuildContext context) {
    final theme = Theme.of(context);
    
    switch (this) {
      case TransactionType.sent:
        return TransactionTypeStyle(
          icon: Icons.arrow_upward,
          color: theme.colorScheme.error,
        );
      case TransactionType.received:
        return TransactionTypeStyle(
          icon: Icons.arrow_downward,
          color: theme.colorScheme.primary,
        );
      case TransactionType.buy:
        return TransactionTypeStyle(
          icon: Icons.add,
          color: theme.colorScheme.primary,
        );
      case TransactionType.sell:
        return TransactionTypeStyle(
          icon: Icons.remove,
          color: theme.colorScheme.error,
        );
      case TransactionType.unknown:
        return TransactionTypeStyle(
          icon: Icons.help_outline,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        );
    }
  }
}
