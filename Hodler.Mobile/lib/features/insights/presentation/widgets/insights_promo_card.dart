import 'package:flutter/material.dart';
import 'package:hodler/core/widgets/promo_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The dashboard's entry point to the insights page.
///
/// It shares the ledger promo's anatomy and sits directly under it, in the same
/// column beside the yearly chart, so the two entries split that column instead
/// of one tall ledger tile carrying all the empty space. It keeps the glass
/// surface: the ledger card already owns the tinted format.
class InsightsPromoCard extends StatelessWidget {
  final VoidCallback onTap;

  const InsightsPromoCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PromoCard(
      icon: Icons.menu_book_outlined,
      title: l10n.insightsPromoTitle,
      body: l10n.insightsPromoBody,
      actionLabel: l10n.insightsPromoAction,
      onTap: onTap,
    );
  }
}
