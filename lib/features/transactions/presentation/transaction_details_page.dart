import 'package:flutter/material.dart';
import 'package:identity_demo/features/transactions/domain/transaction_info_dto.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';
import 'package:intl/intl.dart';

class TransactionDetailsPage extends StatelessWidget {
  final TransactionInfoDto transaction;

  const TransactionDetailsPage({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var textTheme = theme.textTheme;

    IconData icon;
    Color color;
    switch (transaction.type) {
      case TransactionType.sent:
        icon = Icons.arrow_upward;
        color = theme.colorScheme.error;
        break;
      case TransactionType.received:
        icon = Icons.arrow_downward;
        color = theme.colorScheme.primary;
        break;
      case TransactionType.buy:
        icon = Icons.add;
        color = theme.colorScheme.primary;
        break;
      case TransactionType.sell:
        icon = Icons.remove;
        color = theme.colorScheme.error;
        break;
      case TransactionType.unknown:
        icon = Icons.help_outline;
        color = theme.colorScheme.onSurface.withValues(alpha: 0.6);
        break;
    }

    var currencyFormat = NumberFormat.currency(
      symbol: transaction.fiatAmount.fiatCurrency.symbol,
      decimalDigits: 2,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Transaction type icon and label
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Icon(icon, color: color, size: 40),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      transaction.type.label,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Transaction details card
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.surface,
                    width: 2,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                        context,
                        label: 'Bitcoin Amount',
                        value: '${transaction.btcAmount} ₿',
                        valueColor: transaction.type == TransactionType.sell
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        label: 'Fiat Amount',
                        value: currencyFormat.format(transaction.fiatAmount.amount),
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        label: 'Market Price',
                        value: currencyFormat.format(transaction.marketPrice.amount),
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        label: 'Currency',
                        value: transaction.fiatAmount.fiatCurrency.name,
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        label: 'Date & Time',
                        value: DateFormat('yyyy-MM-dd HH:mm:ss')
                            .format(transaction.timestamp),
                      ),
                      if (transaction.source != null) ...[
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          context,
                          label: 'Source',
                          value: transaction.source!.name,
                        ),
                      ],
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        label: 'Transaction ID',
                        value: transaction.id,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required String label,
    required String value,
    Color? valueColor,
  }) {
    var theme = Theme.of(context);
    var textTheme = theme.textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
