import 'package:flutter/material.dart';
import 'package:identity_demo/core/extensions/transaction_type_extensions.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';

class TransactionTypeIcon extends StatelessWidget {
  final TransactionType type;
  final double size;
  final double iconSize;

  const TransactionTypeIcon({
    super.key,
    required this.type,
    this.size = 40,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    final style = type.getStyle(context);
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: style.color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: Icon(style.icon, color: style.color, size: iconSize),
    );
  }
}
