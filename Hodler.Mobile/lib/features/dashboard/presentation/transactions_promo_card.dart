import 'package:flutter/material.dart';
import 'package:hodler/core/widgets/promo_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The dashboard's ledger entry: the primary promo in the column it shares with
/// the insights tile.
class TransactionsPromoCard extends StatelessWidget {
  final VoidCallback onTap;

  const TransactionsPromoCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PromoCard(
      icon: Icons.receipt_long,
      title: l10n.transactions,
      body: l10n.browseLedgerDescription,
      actionLabel: l10n.viewLedger,
      onTap: onTap,
      tone: PromoCardTone.tinted,
    );
  }
}
