import 'package:flutter/material.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/widgets/section_header.dart';
import 'package:hodler/core/widgets/section_link.dart';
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

  /// How many rows this section shows before deferring to [onSeeAll].
  ///
  /// The dashboard keeps its source area to three exchanges; the full list
  /// lives on its own page. Null shows every exchange.
  final int? maxVisible;

  /// Opens the page listing every connected exchange. Only rendered when
  /// [maxVisible] actually hides rows.
  final VoidCallback? onSeeAll;

  /// False on the dedicated list page, where the app bar already names the
  /// section.
  final bool showHeader;

  /// Horizontal inset around the header and rows. The dashboard already pads
  /// its scroll view, so it passes zero to line this section's cards up with
  /// the cards above; the dedicated list page keeps the default gutter.
  final double horizontalPadding;

  const ConnectedExchanges({
    super.key,
    required this.exchanges,
    required this.onDisconnect,
    this.maxVisible,
    this.onSeeAll,
    this.showHeader = true,
    this.horizontalPadding = 16,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (exchanges.isEmpty) return const SizedBox.shrink();

    final visible = maxVisible == null || exchanges.length <= maxVisible!
        ? exchanges
        : exchanges.take(maxVisible!).toList();
    final hasHiddenRows = visible.length < exchanges.length;
    final seeAll = hasHiddenRows ? onSeeAll : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: SectionHeader(
              title: l10n.connectedExchanges,
              icon: Icons.swap_horiz,
              trailing: seeAll == null
                  ? null
                  : SectionLink(label: l10n.seeAll, onTap: seeAll),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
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
                  for (final exchange in visible)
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
