import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/chart_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/insights/domain/bitcoin_price_point.dart';
import 'package:hodler/features/insights/domain/market_context.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_format.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart' as intl;

/// Where the bitcoin price stands today, compared with the closes a week, a
/// month and a year ago — with that year of closes drawn under the figures.
///
/// The band is the page's opening statement: the price gets the weight, the
/// three moves give it context, and the chart shows the path between them. The
/// line is the same one the dashboard charts for a portfolio, so the two
/// surfaces read as one family. Everything here is public market data, so
/// privacy mode leaves it readable; only the user's own amounts are masked
/// elsewhere on the page. [market] and [history] are null while they load and
/// never fall back to a made-up value.
class MarketContextCard extends StatelessWidget {
  final double? currentPrice;
  final FiatCurrency currency;
  final MarketContext? market;

  /// Stored daily closes behind the chart, oldest first. An empty list means
  /// the instance has no history to draw, which the card says plainly.
  final List<BitcoinPricePoint>? history;

  /// True while the closes are being fetched, so the three moves and the chart
  /// show a skeleton instead of an "unavailable" state.
  final bool loading;

  /// Width at which the price and the three moves sit side by side instead of
  /// stacking.
  static const double _horizontalMinWidth = 720;

  /// The chart is the card's bottom edge, so it grows on a wide card and stays
  /// compact on a phone where the axis would otherwise dominate the figures.
  static const double _chartHeightWide = 210;
  static const double _chartHeightCompact = 160;

  const MarketContextCard({
    super.key,
    required this.currentPrice,
    required this.currency,
    this.market,
    this.history,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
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

          // The chart sits on the card's bottom edge like the fear and greed
          // card's footer. When the row stretches this card to a taller
          // neighbour, the free space collects above the chart instead of
          // leaving a pool of empty glass under the copy.
          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              figures,
              SizedBox(height: context.spacing.xl),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.insightsPriceChartWindow.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: context.spacing.sm),
                  _PriceChart(
                    points: _chartPoints,
                    currency: currency,
                    loading: loading,
                    height: horizontal ? _chartHeightWide : _chartHeightCompact,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  /// The stored closes plus the live price as the last point, so the line ends
  /// on the figure the card reports instead of stopping at yesterday's close.
  List<BitcoinPricePoint> get _chartPoints {
    final closes = history ?? const <BitcoinPricePoint>[];
    final price = currentPrice;
    if (closes.isEmpty || price == null) return closes;

    return [...closes, BitcoinPricePoint(date: DateTime.now(), price: price)];
  }
}

/// The year of stored closes as the same line-and-area chart the dashboard
/// uses for portfolio value.
///
/// The line takes the gain or loss colour of the window it draws; the missing
/// history state is a sentence in the chart's space, never a flat line at zero.
/// The chart stays left-to-right inside RTL layouts, as a value axis does.
class _PriceChart extends StatelessWidget {
  final List<BitcoinPricePoint> points;
  final FiatCurrency currency;
  final bool loading;
  final double height;

  const _PriceChart({
    required this.points,
    required this.currency,
    required this.loading,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;

    if (loading) {
      return ShimmerLoading(height: height, borderRadius: 12);
    }

    if (points.length < 2) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            l10n.insightsPriceHistoryUnavailable,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final spots = [
      for (var index = 0; index < points.length; index++)
        FlSpot(index.toDouble(), points[index].price),
    ];
    final locale = Localizations.localeOf(context).toLanguageTag();
    final chart = ChartService.buildLineChart(
      spots: spots,
      delta: points.last.price - points.first.price,
      context: context,
      showTouchIndicators: true,
      tooltipText: (index) {
        final point = points[index];
        return '${InsightsFormat.fiat(point.price, currency)}\n'
            '${intl.DateFormat.yMMMd(locale).format(point.date)}';
      },
    );

    return Semantics(
      label: l10n.insightsPriceChartLabel,
      child: ExcludeSemantics(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(height: height, child: chart),
        ),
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
