import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/features/dashboard/domain/exchange/exchange_data.dart';
import 'package:hodler/features/dashboard/domain/exchange/exchange_dto.dart';
import 'package:hodler/features/dashboard/presentation/exchange/exchange_details_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../../../core/constants/ui_constants.dart';
import '../../application/exchange/exchange_bloc.dart';
import '../../application/exchange/exchange_event.dart';

class ExchangeCardView extends StatelessWidget {
  final ExchangeDto exchange;

  const ExchangeCardView({super.key, required this.exchange});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final exchangeInfo =
        ExchangeData.getExchangeById(exchange.cryptoExchangeId);
    final connectedSince =
        '${l10n.connected}: ${FormattingService.formatDate(exchange.connectedSince, locale)}';
    final lastSynced = exchange.lastSynced != null
        ? '${l10n.lastSynced}: ${FormattingService.formatDateTime(exchange.lastSynced!, locale)}'
        : l10n.notSyncedYet;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExchangeDetailsPage(exchange: exchange),
          ),
        );
      },
      child: Dismissible(
        key: Key(exchange.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          color: Colors.red,
          child: const Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(Icons.delete, color: Colors.white),
          ),
        ),
        confirmDismiss: (_) async {
          return await _showDisconnectDialog(context);
        },
        onDismissed: (_) {},
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.tertiary,
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (exchangeInfo != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      exchangeInfo.logoPath,
                      width: 48,
                      height: 48,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.tertiary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.account_balance),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.tertiary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.account_balance),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exchange.name,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.0,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        connectedSince,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lastSynced,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    context
                        .read<ExchangeBloc>()
                        .add(SyncExchange(exchange.cryptoExchangeId));
                  },
                  icon: const Icon(Icons.sync),
                  tooltip: 'Sync transactions',
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(UiConstants.radiusSm),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _showDisconnectDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    bool removeTransactions = false;
    return await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (builderContext, setState) => AlertDialog(
          title: Text(l10n.disconnectExchange),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.confirmDisconnectExchange),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: removeTransactions,
                    onChanged: (val) =>
                        setState(() => removeTransactions = val ?? false),
                  ),
                  Expanded(
                    child: Text(l10n.removeAllTransactionsFromSource),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancel)),
            TextButton(
                onPressed: () {
                  context.read<ExchangeBloc>().add(DisconnectExchange(
                        exchange.cryptoExchangeId,
                        removeTransactions,
                      ));
                  Navigator.pop(dialogContext, true);
                },
                child: Text(l10n.disconnect,
                    style: const TextStyle(color: Colors.red))),
          ],
        ),
      ),
    );
  }
}
