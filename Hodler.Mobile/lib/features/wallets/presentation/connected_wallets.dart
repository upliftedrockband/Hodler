import 'package:flutter/material.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/widgets/section_header.dart';
import 'package:hodler/core/widgets/section_link.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/wallets/presentation/wallet_card_view.dart';
import 'package:hodler/l10n/app_localizations.dart';

class ConnectedWallets extends StatelessWidget {
  final List<BitcoinWalletDto> wallets;

  /// Current per-BTC fiat price used to price each wallet's balance.
  final FiatAmountDto? currentBitcoinPrice;

  /// Called after a row has animated away; the caller removes it from [wallets]
  /// and issues the disconnect request.
  final ValueChanged<BitcoinWalletDto> onDisconnect;

  /// Opens the rename/avatar sheet for the swiped wallet.
  final ValueChanged<BitcoinWalletDto> onEdit;
  final bool valuesHidden;

  /// How many rows this section shows before deferring to [onSeeAll].
  ///
  /// The dashboard keeps its source area to three wallets and three exchanges;
  /// the full list lives on its own page. Null shows every wallet.
  final int? maxVisible;

  /// Opens the page listing every connected wallet. Only rendered when
  /// [maxVisible] actually hides rows.
  final VoidCallback? onSeeAll;

  /// False on the dedicated list page, where the app bar already names the
  /// section.
  final bool showHeader;

  /// Horizontal inset around the header and rows. The dashboard already pads
  /// its scroll view, so it passes zero to line this section's cards up with
  /// the cards above; the dedicated list page keeps the default gutter.
  final double horizontalPadding;

  const ConnectedWallets({
    super.key,
    required this.wallets,
    this.currentBitcoinPrice,
    required this.onDisconnect,
    required this.onEdit,
    this.valuesHidden = false,
    this.maxVisible,
    this.onSeeAll,
    this.showHeader = true,
    this.horizontalPadding = 16,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (wallets.isEmpty) return const SizedBox.shrink();

    final visible = maxVisible == null || wallets.length <= maxVisible!
        ? wallets
        : wallets.take(maxVisible!).toList();
    final hasHiddenRows = visible.length < wallets.length;
    final seeAll = hasHiddenRows ? onSeeAll : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: SectionHeader(
              title: l10n.connectedWallets,
              icon: Icons.wallet,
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
                  for (final wallet in visible)
                    SizedBox(
                      key: ValueKey(wallet.id),
                      width: itemWidth,
                      child: WalletCardView(
                        wallet: wallet,
                        currentBitcoinPrice: currentBitcoinPrice,
                        onDismissed: () => onDisconnect(wallet),
                        onEdit: () => onEdit(wallet),
                        valuesHidden: valuesHidden,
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
