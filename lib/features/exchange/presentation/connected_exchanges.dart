import 'package:flutter/material.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/widgets/section_header.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';
import 'package:hodler/features/exchange/presentation/exchange_card_view.dart';
import 'package:hodler/l10n/app_localizations.dart';

class ConnectedExchanges extends StatelessWidget {
  final List<ExchangeDto> exchanges;

  /// Called after a row has animated away; the caller removes it from
  /// [exchanges] and issues the disconnect request. [removeTransactions]
  /// carries the dialog's "also delete imported transactions" choice.
  final void Function(ExchangeDto exchange, bool removeTransactions)
  onDisconnect;

  const ConnectedExchanges({
    super.key,
    required this.exchanges,
    required this.onDisconnect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (exchanges.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionHeader(
            title: l10n.connectedExchanges,
            icon: Icons.swap_horiz,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const gap = 10.0;
              final isWide =
                  constraints.maxWidth >= UiConstants.sourcesTwoColumnMinWidth;
              final columns = isWide ? 2 : 1;
              final itemWidth = columns == 1
                  ? constraints.maxWidth
                  : (constraints.maxWidth - gap) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final exchange in exchanges)
                    SizedBox(
                      key: ValueKey(exchange.id),
                      width: itemWidth,
                      child: ExchangeCardView(
                        exchange: exchange,
                        onDismissed: (removeTransactions) =>
                            onDisconnect(exchange, removeTransactions),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
