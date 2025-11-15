import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/features/transactions/domain/transaction_info_dto.dart';
import 'package:intl/intl.dart';

import '../domain/blockchain_transaction_dto.dart';
import '../domain/transaction_details.dart';
import '../domain/transaction_type.dart';
import 'package:identity_demo/features/transactions/presentation/widgets/detail_row.dart';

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
    final l10n = AppLocalizations.of(context)!;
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
                  backgroundColor: amountColor.withValues(alpha: 0.15),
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
              '${isReceive ? '+' : '-'}${FormattingService.bitcoinAmount(btcAmount)}',
              style: theme.textTheme.titleLarge?.copyWith(color: amountColor),
            ),
            const SizedBox(height: 8),
            Divider(),
            DetailRow(label: l10n.date, value: dateString),
            if (isBlockchain) ...[
              DetailRow(label: l10n.chain, value: 'BTC'),
              DetailRow(
                  label: l10n.status,
                  value:
                      (transaction as BlockchainTransactionDto).status.label),
              DetailRow(
                  label: l10n.from,
                  value: (transaction as BlockchainTransactionDto).fromAddress,
                  copyPostfix: true),
              DetailRow(
                  label: l10n.to,
                  value: (transaction as BlockchainTransactionDto).toAddress,
                  copyPostfix: true),
              DetailRow(
                  label: l10n.transactionHash,
                  value:
                      (transaction as BlockchainTransactionDto).transactionHash,
                  copyPostfix: true),
            ],
            if (isManual) ...[
              DetailRow(label: l10n.pricePerCoin, value: pricePerCoin),
              if ((transaction as TransactionInfoDto).source != null)
                DetailRow(
                    label: l10n.source,
                    value: (transaction as TransactionInfoDto)
                            .source!
                            .identifier ??
                        '',
                    copyPostfix: true),
            ],
            DetailRow(
                label: l10n.fee,
                value: isBlockchain
                    ? ((transaction as BlockchainTransactionDto).networkFee == 0
                        ? l10n.noFee
                        : (transaction as BlockchainTransactionDto)
                            .networkFee
                            .toString())
                    : l10n.noFee),
            const SizedBox(height: 24),
            if (isManual && (onEdit != null || onRemove != null))
              Row(
                children: [
                  if (onEdit != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit),
                        label: Text(l10n.edit),
                      ),
                    ),
                  if (onEdit != null && onRemove != null)
                    const SizedBox(width: 16),
                  if (onRemove != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onRemove,
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: Text(l10n.remove),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
