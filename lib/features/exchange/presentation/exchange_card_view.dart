import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/exchange/domain/exchange_data.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';
import 'package:hodler/features/exchange/presentation/exchange_details_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../application/exchange_bloc.dart';
import '../application/exchange_event.dart';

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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Dismissible(
        key: Key(exchange.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsetsDirectional.only(end: 20),
          decoration: BoxDecoration(
            color: AppThemes.error,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.delete_outline, color: Colors.white),
        ),
        confirmDismiss: (_) async {
          return await _showDisconnectDialog(context);
        },
        onDismissed: (_) {},
        child: Semantics(
            button: true,
            label: '${l10n.exchange} · ${exchange.cryptoExchangeId.name}',
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExchangeDetailsPage(exchange: exchange),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    if (exchangeInfo != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          exchangeInfo.logoPath,
                          width: 44,
                          height: 44,
                          errorBuilder: (context, error, stackTrace) =>
                              _placeholderIcon(),
                        ),
                      )
                    else
                      _placeholderIcon(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exchange.name,
                            style: context.theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            connectedSince,
                            style: context.theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            lastSynced,
                            style: context.theme.textTheme.bodySmall
                                ?.copyWith(fontSize: 11),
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
                      icon: const Icon(Icons.sync, size: 20),
                      tooltip: AppLocalizations.of(context)!.syncTransactions,
                      style: IconButton.styleFrom(
                        backgroundColor:
                            AppThemes.primary.withValues(alpha: 0.15),
                        foregroundColor: AppThemes.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: Color(0xFF94A3B8),
                    ),
                  ],
                ),
              ),
            )),
      ),
    );
  }

  Widget _placeholderIcon() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppThemes.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.account_balance,
        color: AppThemes.primary,
        size: 22,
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
                  Expanded(child: Text(l10n.removeAllTransactionsFromSource)),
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
