import 'package:flutter/material.dart';
import 'package:identity_demo/core/extensions/transaction_type_extensions.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/core/widgets/transaction_type_icon.dart';
import 'package:identity_demo/features/transactions/domain/transaction_info_dto.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';
import 'package:intl/intl.dart';

class TransactionDetailsPage extends StatelessWidget {
  final TransactionInfoDto transaction;

  const TransactionDetailsPage({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final typeStyle = transaction.type.getStyle(context);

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
                    TransactionTypeIcon(
                      type: transaction.type,
                      size: 80,
                      iconSize: 40,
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
                        value: FormattingService.bitcoinAmount(
                            transaction.btcAmount),
                        valueColor: typeStyle.color,
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        label: 'Fiat Amount',
                        value: transaction.fiatAmount.toString(),
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        label: 'Market Price',
                        value: transaction.marketPrice.toString(),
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
                          value: transaction.source!.name ??
                              transaction.source!.type.name,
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
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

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
