import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';
import 'package:intl/intl.dart';

import '../domain/blockchain_transaction_dto.dart';

class BlockchainTransactionCardView extends StatelessWidget {
  final BlockchainTransactionDto transaction;
  final VoidCallback? onTap;

  const BlockchainTransactionCardView(this.transaction,
      {super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tx = transaction;
    final btcAmount = tx.btcAmount;
    final fiat = tx.fiatAmountOrValue;
    final marketPrice = tx.marketPrice;
    final dateString = DateFormat('yyyy-MM-dd HH:mm').format(tx.timestamp);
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
    final idOrHash = transaction.transactionHash;
    final idShort = FormattingService.shorten(idOrHash);

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: theme.colorScheme.surface, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: amountColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(type.icon, color: amountColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(type.label, style: theme.textTheme.bodyLarge),
                      Text(fiatString, style: theme.textTheme.bodySmall),
                      Row(
                        children: [
                          Text(idShort,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey)),
                          IconButton(
                            icon: const Icon(Icons.copy,
                                size: 14, color: Colors.grey),
                            onPressed: () {
                              FormattingService.copyToClipboard(idOrHash);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.copied)),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isReceive ? '+' : '-'}${btcAmount.toStringAsFixed(5)} ₿',
                    style:
                        theme.textTheme.bodyLarge?.copyWith(color: amountColor),
                  ),
                  Text(
                    dateString,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: const Color(0xFF8AAABF)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
