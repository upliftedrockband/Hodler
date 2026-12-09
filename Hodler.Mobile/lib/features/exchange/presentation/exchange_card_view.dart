import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_event.dart';
import 'package:hodler/features/exchange/domain/exchange_data.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';
import 'package:hodler/features/exchange/presentation/exchange_details_page.dart';
import 'package:hodler/features/exchange/presentation/exchange_logo.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExchangeCardView extends StatefulWidget {
  final ExchangeDto exchange;

  /// Called after the row has animated away, with the dialog's "remove all
  /// transactions" choice. The owning section removes the row from its list in
  /// the same frame, so the widget is never rebuilt after dismissal.
  final ValueChanged<bool> onDismissed;

  const ExchangeCardView({
    super.key,
    required this.exchange,
    required this.onDismissed,
  });

  @override
  State<ExchangeCardView> createState() => _ExchangeCardViewState();
}

class _ExchangeCardViewState extends State<ExchangeCardView> {
  bool _removeTransactionsOnDismiss = false;

  ExchangeDto get exchange => widget.exchange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final exchangeInfo = ExchangeData.getExchangeById(
      exchange.cryptoExchangeId,
    );
    // An exchange withdrawn from the picker can still have a stored connection;
    // it renders and disconnects normally, but its trade history cannot be
    // imported, so the sync action is replaced by a plain note.
    final isSupported = exchangeInfo?.isSupported ?? true;
    final connectedSince =
        '${l10n.connected}: ${FormattingService.formatDate(exchange.connectedSince, locale)}';
    final status = isSupported
        ? exchange.lastSynced != null
              ? '${l10n.lastSynced}: ${FormattingService.formatDateTime(exchange.lastSynced!, locale)}'
              : l10n.notSyncedYet
        : l10n.exchangeNotSupported;

    return Dismissible(
      key: Key(exchange.id),
      // Same gesture as every other row: towards the start (right in LTR)
      // disconnects. There is no edit action for an exchange.
      direction: DismissDirection.startToEnd,
      background: Container(
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsetsDirectional.only(start: 20),
        decoration: BoxDecoration(
          color: AppThemes.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        final removeTransactions = await _showDisconnectDialog(context);
        if (removeTransactions == null) return false;
        _removeTransactionsOnDismiss = removeTransactions;
        return true;
      },
      onDismissed: (_) => widget.onDismissed(_removeTransactionsOnDismiss),
      child: Semantics(
        button: true,
        label: '${l10n.exchange} · ${exchange.cryptoExchangeId.name}',
        customSemanticsActions: {
          CustomSemanticsAction(label: l10n.disconnect): () async {
            final removeTransactions = await _showDisconnectDialog(context);
            if (removeTransactions == null) return;
            widget.onDismissed(removeTransactions);
          },
        },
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
                  ExchangeLogo(
                    logoPath: exchangeInfo.logoPath,
                    name: exchangeInfo.name,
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
                        status,
                        style: context.theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSupported)
                  IconButton(
                    onPressed: () {
                      context.read<ExchangeBloc>().add(
                        SyncExchange(exchange.cryptoExchangeId),
                      );
                    },
                    icon: const Icon(Icons.sync, size: 20),
                    tooltip: AppLocalizations.of(context)!.syncTransactions,
                    style: IconButton.styleFrom(
                      backgroundColor: AppThemes.primary.withValues(
                        alpha: 0.15,
                      ),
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
        ),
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

  /// Returns the "remove all transactions" choice, or null when cancelled.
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
              onPressed: () => Navigator.pop(dialogContext, null),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, removeTransactions),
              child: Text(
                l10n.disconnect,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
