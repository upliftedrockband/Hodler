import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/chart_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/global_constants.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/core/widgets/period_pills.dart';
import 'package:hodler/features/insights/domain/bitcoin_price_point.dart';
import 'package:hodler/features/insights/domain/market_context.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_format.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart' as intl;

/// Where the bitcoin price stands today, compared with the closes a week, a
/// month and a year ago — with the stored closes drawn under the figures.
///
/// The band is the page's opening statement: the price gets the weight, the
/// three moves give it context, and the chart shows the path between them. Its
/// window is picked with the same pill selector the dashboard's portfolio chart
/// uses, so the two surfaces read as one family. The line is public market
/// data, so privacy mode leaves the card readable; only the user's own amounts
/// are masked elsewhere on the page. [market] and [history] are null while they
/// load and never fall back to a made-up value.
class MarketContextCard extends StatefulWidget {
  final double? currentPrice;
  final FiatCurrency currency;
  final MarketContext? market;

  /// The opening year's stored daily closes, oldest first. An empty list means
  /// the instance has no history to draw, which the card says plainly; the
  /// wider windows are read through [loadHistory] when they are picked.
  final List<BitcoinPricePoint>? history;

  /// Reads the closes for a window the pills select. The card caches every
  /// window it has drawn, so returning to one is instant. Windows wider than
  /// the API's per-request cap are chunked by the service, not here.
  final Future<List<BitcoinPricePoint>> Function(DateTime from, DateTime to)?
  loadHistory;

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
    this.loadHistory,
    this.loading = false,
  });

  @override
  State<MarketContextCard> createState() => _MarketContextCardState();
}

/// The windows the price chart can draw.
///
/// The card opens on the year — the same stretch the one-year move beside the
/// price describes — and the wider windows are read when they are picked, not
/// on load. `Max` starts where the dashboard's portfolio chart starts, at
/// Bitcoin's own beginning.
enum _PriceRange {
  week('1W', 7),
  month('1M', 30),
  threeMonths('3M', 90),
  sixMonths('6M', 180),
  year('1Y', 365),
  twoYears('2Y', 730),
  threeYears('3Y', 1095),
  max('Max', null);

  final String label;

  /// Length of the window in days, or null for everything the instance holds.
  final int? days;

  const _PriceRange(this.label, this.days);

  DateTime start(DateTime now) => days == null
      ? GlobalConstants.bitcoinWhitePaperPublicationDate
      : now.subtract(Duration(days: days!));
}

class _MarketContextCardState extends State<MarketContextCard> {
  /// Opens on the year, so the line and the one-year move reported beside the
  /// price describe the same stretch of time.
  _PriceRange _range = _PriceRange.year;

  /// The closes read for each window, keyed by the window itself.
  final Map<_PriceRange, List<BitcoinPricePoint>> _closes = {};
  final Set<_PriceRange> _fetching = {};

  @override
  void initState() {
    super.initState();
    final history = widget.history;
    if (history != null) _closes[_PriceRange.year] = history;
  }

  @override
  void didUpdateWidget(covariant MarketContextCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.history, widget.history)) return;

    // A refresh re-reads the year. The other windows were slices of the old
    // read, so they are dropped rather than left to mix two series.
    _closes.clear();
    final history = widget.history;
    if (history != null) _closes[_PriceRange.year] = history;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final price = widget.currentPrice;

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
        // Before the summary arrives the figure is unknown, not missing: the
        // skeleton says "still reading" where an en dash would claim the price
        // is unavailable.
        if (price == null && widget.loading)
          const ShimmerLoading(width: 220, height: 34, borderRadius: 8)
        else
          Text(
            price == null
                ? '\u2014'
                : InsightsFormat.fiat(price, widget.currency),
            textDirection: TextDirection.ltr,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 34,
              letterSpacing: -0.8,
            ),
          ),
        SizedBox(height: context.spacing.sm),
        // The move the selected chart window describes, set under the price so
        // the headline figure and its change stay one statement while the pills
        // below switch windows.
        _PeriodChange(
          period: _range.label,
          change: _windowChange,
          loading: _isLoading,
        ),
      ],
    );

    final changes = widget.loading
        ? const _ChangeRowSkeleton()
        : Row(
            children: [
              Expanded(
                child: _ChangeStat(
                  label: l10n.insightsChange7d,
                  change: widget.market?.sevenDays,
                ),
              ),
              Expanded(
                child: _ChangeStat(
                  label: l10n.insightsChange30d,
                  change: widget.market?.thirtyDays,
                ),
              ),
              Expanded(
                child: _ChangeStat(
                  label: l10n.insightsChange1y,
                  change: widget.market?.oneYear,
                ),
              ),
            ],
          );

    final padding = InsightsCard.paddingFor(context);
    final stretched = InsightsCardSlot.isStretchedOf(context);
    final content = InsightsCardContent(
      padding: padding,
      builder: (context, width) {
        final horizontal = width >= MarketContextCard._horizontalMinWidth;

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
        // neighbour, the free space collects above the chart's selector
        // instead of leaving a pool of empty glass under the copy.
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            figures,
            SizedBox(height: context.spacing.xl),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PriceChart(
                  points: _chartPoints,
                  currency: widget.currency,
                  loading: _isLoading,
                  height: horizontal
                      ? MarketContextCard._chartHeightWide
                      : MarketContextCard._chartHeightCompact,
                ),
                SizedBox(height: context.spacing.sm),
                ScrollablePeriodPills(
                  labels: [for (final range in _PriceRange.values) range.label],
                  selectedIndex: _PriceRange.values.indexOf(_range),
                  maxWidth: width,
                  onSelected: (index) =>
                      _selectRange(_PriceRange.values[index]),
                ),
              ],
            ),
          ],
        );
      },
    );

    return GlassCard(
      padding: padding,
      child: stretched
          // In a paired row the card is as tall as its neighbour; the content
          // fills that height so the chart keeps its place on the card's base.
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [Expanded(child: content)],
            )
          : content,
    );
  }

  /// The closes the card can draw for [range].
  ///
  /// An exact read wins; otherwise any wider window already read covers it, so
  /// narrowing (1Y to 1W, or Max to 3Y) never goes back to the instance.
  List<BitcoinPricePoint>? _closesFor(_PriceRange range) {
    final exact = _closes[range];
    if (exact != null) return exact;

    for (final entry in _closes.entries) {
      final wider = entry.key.days;
      if (wider == null) return entry.value; // Max covers everything.
      if (range.days != null && wider > range.days!) return entry.value;
    }
    return null;
  }

  /// True while the selected window is being read. The page-level load keeps
  /// the opening year's skeleton up; every other window only shows one once it
  /// is picked.
  bool get _isLoading =>
      _fetching.contains(_range) ||
      (_closesFor(_range) == null && widget.loading);

  /// Applies the range the user picked and reads its closes the first time it
  /// is requested. A window already drawn is kept, so moving between them never
  /// re-fetches what the card already has.
  void _selectRange(_PriceRange range) {
    if (range == _range) return;
    setState(() => _range = range);
    _ensureLoaded(range);
  }

  void _ensureLoaded(_PriceRange range) {
    if (_closesFor(range) != null || _fetching.contains(range)) return;
    final loadHistory = widget.loadHistory;
    if (loadHistory == null || widget.currency == FiatCurrency.none) return;

    final now = DateTime.now();
    setState(() => _fetching.add(range));
    loadHistory(range.start(now), now).then(
      (points) {
        if (!mounted) return;
        setState(() {
          _fetching.remove(range);
          _closes[range] = points;
        });
      },
      onError: (Object _) {
        // The window stays unread, so picking it again retries instead of
        // leaving a chart that will never load.
        if (!mounted) return;
        setState(() => _fetching.remove(range));
      },
    );
  }

  /// The stored closes inside the selected window plus the live price as the
  /// last point, so the line ends on the figure the card reports instead of
  /// stopping at yesterday's close.
  List<BitcoinPricePoint> get _chartPoints {
    final closes = _closesFor(_range) ?? const <BitcoinPricePoint>[];
    final price = widget.currentPrice;
    if (closes.isEmpty || price == null) return closes;

    final now = DateTime.now();
    // Compare whole days: the stored closes sit at midnight, so a window must
    // include its own start date rather than beginning with the next close.
    final from = DateUtils.dateOnly(_range.start(now));
    return [
      for (final point in closes)
        if (!point.date.isBefore(from)) point,
      BitcoinPricePoint(date: now, price: price),
    ];
  }

  /// The move across the selected window, measured from its first stored close
  /// to the live price that ends the line — the same pair the line takes its
  /// gain or loss colour from. Unknown until the window has been read, or when
  /// the card has no live price to compare against.
  double? get _windowChange {
    if (widget.currentPrice == null) return null;

    final points = _chartPoints;
    if (points.length < 2) return null;

    final start = points.first.price;
    if (start <= 0) return null;
    return (points.last.price - start) / start * 100;
  }
}

/// The stored closes as the same line-and-area chart the dashboard uses for
/// portfolio value.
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

  /// A phone cannot show more than a few hundred distinct days on a 160px line,
  /// and the curved path is rebuilt on every touch repaint. A long window is
  /// therefore drawn from evenly spaced samples that keep the first and the
  /// last close, so the line still spans the whole window it reports.
  static const int _maxPoints = 600;

  static List<BitcoinPricePoint> _sampled(List<BitcoinPricePoint> points) {
    if (points.length <= _maxPoints) return points;

    final step = (points.length - 1) / (_maxPoints - 1);
    final sampled = <BitcoinPricePoint>[];
    var previous = -1;
    for (var index = 0; index < _maxPoints; index++) {
      final source = (index * step).round();
      if (source == previous) continue;
      sampled.add(points[source]);
      previous = source;
    }
    return sampled;
  }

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

    final drawn = _sampled(points);
    final spots = [
      for (var index = 0; index < drawn.length; index++)
        FlSpot(index.toDouble(), drawn[index].price),
    ];
    final locale = Localizations.localeOf(context).toLanguageTag();
    final chart = ChartService.buildLineChart(
      spots: spots,
      delta: points.last.price - points.first.price,
      context: context,
      showTouchIndicators: true,
      tooltipText: (index) {
        final point = drawn[index];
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

/// The selected chart window's move, set directly under the price.
///
/// It compares the same two closes the line does — the first close inside the
/// window and the live price that ends it — so the figure and the line's gain
/// or loss colour never disagree. A window still being read keeps a skeleton in
/// the figure's place, and a window with no stored closes reads as an en dash
/// instead of a zero.
class _PeriodChange extends StatelessWidget {
  /// The selected window's label (`1W`, `1Y`, `Max`), shown beside the move so
  /// the number under the price is never mistaken for another window.
  final String period;

  final double? change;
  final bool loading;

  const _PeriodChange({
    required this.period,
    required this.change,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    if (loading) {
      return const SizedBox(
        height: 22,
        width: 124,
        child: ShimmerLoading(height: 22, borderRadius: 6),
      );
    }

    final value = change;
    final color = value == null
        ? cs.onSurfaceVariant
        : value >= 0
        ? AppThemes.positiveColor(context)
        : AppThemes.negativeColor(context);

    return Directionality(
      // A figure and its trend arrow stay left-to-right inside RTL cards, in
      // the same direction as the price above them.
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null) ...[
            Icon(
              value >= 0
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              size: 16,
              color: color,
            ),
            const SizedBox(width: 4),
          ],
          // The move and its window share one run, so the window label never
          // competes with the period pills below for the same text.
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: InsightsFormat.percentOrUnknown(value),
                  style: AppThemes.mono(15, color, fontWeight: FontWeight.w600),
                ),
                TextSpan(
                  text: '  $period',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            key: const ValueKey('insightsPriceWindowChange'),
          ),
        ],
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
