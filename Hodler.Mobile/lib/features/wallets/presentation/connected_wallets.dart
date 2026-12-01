import 'package:flutter/material.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/widgets/section_header.dart';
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

  const ConnectedWallets({
    super.key,
    required this.wallets,
    this.currentBitcoinPrice,
    required this.onDisconnect,
    required this.onEdit,
    this.valuesHidden = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (wallets.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionHeader(
            title: l10n.connectedWallets,
            icon: Icons.wallet,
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
                  for (final wallet in wallets)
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
