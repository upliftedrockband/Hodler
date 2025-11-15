import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:identity_demo/core/extensions/transaction_type_extensions.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/core/widgets/transaction_type_icon.dart';
import 'package:identity_demo/features/transactions/domain/transaction_info_dto.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';
import 'package:intl/intl.dart';
import 'package:identity_demo/features/transactions/presentation/widgets/detail_row.dart';
import 'package:identity_demo/features/transactions/presentation/widgets/surface_card.dart';

class TransactionDetailsPage extends StatelessWidget {
  final TransactionInfoDto transaction;

  const TransactionDetailsPage({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final typeStyle = transaction.type.getStyle(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transactionDetails),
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
              SurfaceCard(
                padding: const EdgeInsets.all(16),
                borderRadius: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DetailRow(
                      label: l10n.bitcoinAmount,
                      value: FormattingService.bitcoinAmount(
                          transaction.btcAmount),
                      valueColor: typeStyle.color,
                    ),
                    const SizedBox(height: 16),
                    DetailRow(
                        label: l10n.fiatAmount,
                        value: transaction.fiatAmount.toString()),
                    const SizedBox(height: 16),
                    DetailRow(
                        label: l10n.marketPrice,
                        value: transaction.marketPrice.toString()),
                    const SizedBox(height: 16),
                    DetailRow(
                        label: l10n.currency,
                        value: transaction.fiatAmount.fiatCurrency.name),
                    const SizedBox(height: 16),
                    DetailRow(
                        label: l10n.dateTime,
                        value: DateFormat('yyyy-MM-dd HH:mm:ss')
                            .format(transaction.timestamp)),
                    if (transaction.source != null) ...[
                      const SizedBox(height: 16),
                      DetailRow(
                          label: l10n.source,
                          value: transaction.source!.name ??
                              transaction.source!.type.name),
                    ],
                    const SizedBox(height: 16),
                    DetailRow(
                      label: l10n.transactionId,
                      value: transaction.id,
                      copyPostfix: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
