import 'package:flutter/material.dart';
import 'package:hodler/core/widgets/promo_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The dashboard's entry point to the Learn & Insights page.
///
/// It defaults to the wide band: a bare graduation-cap mark, the larger heading
/// and the full sentence that match a reading surface. The dashboard asks for
/// the [PromoCardLayout.plated] tile when the card shares the column beside the
/// yearly chart, because the band's type and action gap need the width of a
/// full row and would otherwise push that pair taller than the chart.
///
/// The band takes the tinted surface because it is the row's only entry; the
/// tile keeps glass, since the ledger above it already owns the tint. A caller
/// can override [tone] — the dashboard's full-width stack does, so its insights
/// tile keeps the accent surface while matching the ledger tile's dimensions.
class InsightsPromoCard extends StatelessWidget {
  final VoidCallback onTap;
  final PromoCardLayout layout;
  final PromoCardTone? tone;

  const InsightsPromoCard({
    super.key,
    required this.onTap,
    this.layout = PromoCardLayout.band,
    this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBand = layout == PromoCardLayout.band;

    return PromoCard(
      icon: Icons.school_outlined,
      title: l10n.insightsPromoTitle,
      body: l10n.insightsPromoBody,
      actionLabel: l10n.insightsPromoAction,
      onTap: onTap,
      tone: tone ?? (isBand ? PromoCardTone.tinted : PromoCardTone.glass),
      layout: layout,
    );
  }
}
