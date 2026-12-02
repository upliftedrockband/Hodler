import 'package:flutter/material.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/insights/domain/market_context.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_format.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Where the bitcoin price stands today, compared with the closes a week, a
/// month and a year ago.
///
/// The band is the page's opening statement: the price gets the weight, the
/// three moves give it context. Everything here is public market data, so
/// privacy mode leaves it readable; only the user's own amounts are masked
/// elsewhere on the page. [market] is null while the closes load and never
/// falls back to a made-up value.
class MarketContextCard extends StatelessWidget {
  final double? currentPrice;
  final FiatCurrency currency;
  final MarketContext? market;

  /// True while the closes are being fetched, so the three moves show a
  /// skeleton instead of an "unavailable" dash.
  final bool loading;

  /// Width at which the price and the three moves sit side by side instead of
  /// stacking.
  static const double _horizontalMinWidth = 720;

  const MarketContextCard({
    super.key,
    required this.currentPrice,
    required this.currency,
    this.market,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;
    final price = currentPrice;

    final priceBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.show_chart,
              size: 18,
              color: AppThemes.primaryTextColor(context),
            ),
            SizedBox(width: context.spacing.sm),
            Text(
              l10n.insightsPriceNow,
              style: theme.textTheme.titleMedium?.copyWith(fontSize: 17),
            ),
          ],
        ),
        SizedBox(height: context.spacing.md),
        Text(
          price == null ? '\u2014' : InsightsFormat.fiat(price, currency),
          textDirection: TextDirection.ltr,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontSize: 34,
            letterSpacing: -0.8,
          ),
        ),
      ],
    );

    final changes = loading
        ? const _ChangeRowSkeleton()
        : Row(
            children: [
              Expanded(
                child: _ChangeStat(
                  label: l10n.insightsChange7d,
                  change: market?.sevenDays,
                ),
              ),
              Expanded(
                child: _ChangeStat(
                  label: l10n.insightsChange30d,
                  change: market?.thirtyDays,
                ),
              ),
              Expanded(
                child: _ChangeStat(
                  label: l10n.insightsChange1y,
                  change: market?.oneYear,
                ),
              ),
            ],
          );

    final padding = InsightsCard.paddingFor(context);

    return GlassCard(
      padding: padding,
      child: InsightsCardContent(
        padding: padding,
        builder: (context, width) {
          final horizontal = width >= _horizontalMinWidth;

          final figures = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (horizontal)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(flex: 5, child: priceBlock),
                    SizedBox(width: context.spacing.xl),
                    Expanded(flex: 4, child: changes),
                  ],
                )
              else ...[
                priceBlock,
                SizedBox(height: context.spacing.lg),
                changes,
              ],
            ],
          );

          // The note sits on the card's bottom edge like the fear and greed
          // card's footer. When the row stretches this card to a taller
          // neighbour, the free space collects above the rule instead of
          // leaving a pool of empty glass under the copy.
          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              figures,
              Padding(
                padding: EdgeInsets.only(top: context.spacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(height: 1, color: cs.outline),
                    const SizedBox(height: 10),
                    Text(
                      !loading && (market == null || market!.isEmpty)
                          ? l10n.insightsPriceHistoryUnavailable
                          : l10n.insightsPriceContextNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        height: 1.45,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ChangeStat extends StatelessWidget {
  final String label;
  final double? change;

  const _ChangeStat({required this.label, required this.change});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;
    final value = change;
    final color = value == null
        ? cs.onSurfaceVariant
        : value >= 0
        ? AppThemes.positiveColor(context)
        : AppThemes.negativeColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 10,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            if (value != null) ...[
              Icon(
                value >= 0
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 13,
                color: color,
              ),
              const SizedBox(width: 2),
            ],
            Flexible(
              child: Text(
                InsightsFormat.percentOrUnknown(value),
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppThemes.mono(14, color, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChangeRowSkeleton extends StatelessWidget {
  const _ChangeRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: ShimmerLoading(height: 36, borderRadius: 8)),
        SizedBox(width: 16),
        Expanded(child: ShimmerLoading(height: 36, borderRadius: 8)),
        SizedBox(width: 16),
        Expanded(child: ShimmerLoading(height: 36, borderRadius: 8)),
      ],
    );
  }
}
