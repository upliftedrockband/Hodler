import 'package:flutter/material.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/features/transactions/domain/transaction_info_dto.dart';
import 'package:intl/intl.dart';

import '../domain/blockchain_transaction_dto.dart';
import '../domain/transaction_details.dart';
import '../domain/transaction_type.dart';

class TransactionDetailView extends StatelessWidget {
  final TransactionDetails transaction;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;

  const TransactionDetailView({
    super.key,
    required this.transaction,
    this.onEdit,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBlockchain = transaction is BlockchainTransactionDto;
    final isManual = transaction is TransactionInfoDto;
    final tx = transaction;
    final btcAmount = tx.btcAmount;
    final fiat = tx.fiatAmountOrValue;
    final marketPrice = tx.marketPrice;
    final dateString = DateFormat('MMM d, yyyy hh:mm a').format(tx.timestamp);
    final type = tx.transactionType;
    final isReceive =
        type == TransactionType.received || type == TransactionType.buy;
    final amountColor =
        isReceive ? theme.colorScheme.primary : theme.colorScheme.error;
    final fiatString =
        NumberFormat.simpleCurrency(name: fiat.fiatCurrency.symbol)
            .format(fiat.amount);
    final pricePerCoin =
        NumberFormat.simpleCurrency(name: marketPrice.fiatCurrency.symbol)
            .format(marketPrice.amount);

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: amountColor.withOpacity(0.15),
                  child: Icon(Icons.currency_bitcoin, color: amountColor),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(type.label, style: theme.textTheme.titleLarge),
                    Text(fiatString, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${isReceive ? '+' : '-'}${btcAmount.toStringAsFixed(5)} BTC',
              style: theme.textTheme.titleLarge?.copyWith(color: amountColor),
            ),
            const SizedBox(height: 8),
            Divider(),
            _detailRow(context, 'Date', dateString),
            if (isBlockchain) ...[
              _detailRow(context, 'Chain', 'BTC'),
              _detailRow(context, 'Status',
                  (transaction as BlockchainTransactionDto).status.label),
              _detailRow(context, 'From',
                  (transaction as BlockchainTransactionDto).fromAddress,
                  copyPostfix: true),
              _detailRow(context, 'To',
                  (transaction as BlockchainTransactionDto).toAddress,
                  copyPostfix: true),
              _detailRow(context, 'Transaction hash',
                  (transaction as BlockchainTransactionDto).transactionHash,
                  copyPostfix: true),
            ],
            if (isManual) ...[
              _detailRow(context, 'Price per Coin', pricePerCoin),
              if ((transaction as TransactionInfoDto).source != null)
                _detailRow(
                    context,
                    'Source',
                    (transaction as TransactionInfoDto).source!.identifier ??
                        '',
                    copyPostfix: true),
            ],
            _detailRow(
                context,
                'Fee',
                isBlockchain
                    ? ((transaction as BlockchainTransactionDto).networkFee == 0
                        ? 'No fee'
                        : (transaction as BlockchainTransactionDto)
                            .networkFee
                            .toString())
                    : 'No fee'),
            const SizedBox(height: 24),
            if (isManual && (onEdit != null || onRemove != null))
              Row(
                children: [
                  if (onEdit != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                      ),
                    ),
                  if (onEdit != null && onRemove != null)
                    const SizedBox(width: 16),
                  if (onRemove != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onRemove,
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: const Text('Remove'),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(BuildContext context, String label, String value,
      {bool copyPostfix = false}) {
    final shortened = (label.toLowerCase().contains('address') ||
            label.toLowerCase().contains('hash') ||
            label.toLowerCase().contains('id'))
        ? FormattingService.shorten(value)
        : value;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Row(
            children: [
              Text(shortened, style: const TextStyle(color: Colors.white)),
              if (copyPostfix)
                IconButton(
                  icon: const Icon(Icons.copy, size: 16, color: Colors.white38),
                  onPressed: () {
                    FormattingService.copyToClipboard(value);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$label copied!')),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
