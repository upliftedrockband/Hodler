import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/insights/domain/market_sentiment.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// How heated or fearful the bitcoin market looks, as one 0-100 score.
///
/// The score is the Crypto Fear & Greed Index published by alternative.me and
/// cached by the instance until its next daily reading. The card says what the
/// number means for today's crowd — scared and selling, or confident and buying
/// — rather than how the index is calculated, and it names its source and the
/// time it was measured without the plumbing behind them.
///
/// Sentiment is public market data, so privacy mode leaves the card readable;
/// the page masks the user's holdings, not the market's mood.
class FearGreedCard extends StatelessWidget {
  final MarketSentiment sentiment;

  /// True while the reading is being fetched, so the card shows a skeleton
  /// instead of claiming the index is unavailable.
  final bool loading;

  /// Width at which the gauge and its reading sit side by side instead of
  /// stacking. Below it the gauge would leave the sentence too narrow to read.
  static const double _horizontalMinWidth = 720;

  const FearGreedCard({
    super.key,
    required this.sentiment,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;
    final value = sentiment.value;

    final padding = InsightsCard.paddingFor(context);

    return InsightsCard(
      icon: Icons.speed_rounded,
      title: l10n.insightsSentimentTitle,
      description: l10n.insightsSentimentIntro,
      trailing: loading || value == null
          ? null
          : _BandChip(band: sentiment.band),
      child: loading
          ? const _SentimentSkeleton()
          : InsightsCardContent(
              padding: padding,
              builder: (context, width) {
                final horizontal = width >= _horizontalMinWidth;
                final stretched = InsightsCardSlot.isStretchedOf(context);
                // The dial takes most of the card's measure: a small gauge
                // swimming in the free height of a stretched row reads as an
                // unfinished card.
                final gaugeWidth = horizontal ? 340.0 : 300.0;
                final gauge = _SentimentGauge(
                  value: value,
                  height: horizontal ? 200 : 176,
                  maxWidth: gaugeWidth,
                );

                // What the score means, in the reader's language: the band the
                // reading falls in, said as a fact about the crowd instead of
                // the formula behind the number.
                final meaning = Text(
                  value == null
                      ? l10n.insightsSentimentUnavailable
                      : _bandMeaning(l10n, sentiment.band),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 16,
                    height: 1.5,
                    color: cs.onSurface,
                  ),
                );

                // A wide card puts the reading beside the gauge instead of
                // leaving a pool of empty space under a lone dial; a phone keeps
                // them stacked.
                final reading = horizontal
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(width: gaugeWidth, child: gauge),
                          SizedBox(width: context.spacing.xl),
                          Expanded(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 600),
                              child: meaning,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          gauge,
                          SizedBox(height: context.spacing.md),
                          meaning,
                        ],
                      );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // In a paired row the card is as tall as its neighbour;
                    // the reading takes that extra height, centred, while the
                    // provenance stays on the card's base.
                    if (stretched)
                      Expanded(
                        child: Align(
                          alignment: Alignment.center,
                          child: reading,
                        ),
                      )
                    else
                      reading,
                    SizedBox(height: context.spacing.lg),
                    Container(height: 1, color: cs.outline),
                    const SizedBox(height: 10),
                    _FootLine(
                      provenance: _provenance(context, sentiment.updatedAt),
                      disclaimer: l10n.insightsSentimentContrarian,
                      horizontal: horizontal,
                    ),
                  ],
                );
              },
            ),
    );
  }
}

/// When the publisher measured the reading and who measured it, in one line.
///
/// The index updates once a day, so the timestamp is the honest context for a
/// number that would otherwise look live. The source stays named, because it is
/// published data rather than a measurement of this instance.
String _provenance(BuildContext context, DateTime? updatedAt) {
  final l10n = AppLocalizations.of(context)!;
  final source = l10n.insightsSentimentNote;
  if (updatedAt == null) return source;

  final time = MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(updatedAt),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );

  // The clock time is an LTR quantity inside a sentence that may run RTL.
  return '${l10n.insightsSentimentMeasured} \u2066$time\u2069 \u00B7 $source';
}

/// The provenance and the "not a signal" line, sharing one hairline.
///
/// A wide card puts them at opposite ends so the row carries the full measure;
/// a phone stacks them, because two 11px sentences on one line would wrap into
/// a ragged block.
class _FootLine extends StatelessWidget {
  final String provenance;
  final String disclaimer;
  final bool horizontal;

  const _FootLine({
    required this.provenance,
    required this.disclaimer,
    required this.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;
    final style = theme.textTheme.bodySmall?.copyWith(
      fontSize: 11,
      height: 1.45,
      color: cs.onSurfaceVariant,
    );

    if (!horizontal) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(provenance, style: style),
          const SizedBox(height: 4),
          Text(disclaimer, style: style),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(provenance, style: style)),
        SizedBox(width: context.spacing.lg),
        Flexible(
          child: Text(disclaimer, textAlign: TextAlign.end, style: style),
        ),
      ],
    );
  }
}

/// The half-donut scale with the current reading inside it.
///
/// The five bands run from extreme fear on the left to extreme greed on the
/// right, in the same gain/loss colours the rest of the app uses for direction.
/// A needle rides on the ring rather than across the middle, so it never
/// crosses the figure it is pointing at.
class _SentimentGauge extends StatelessWidget {
  final int? value;

  /// Height of the gauge box; the wide card draws a larger dial.
  final double height;

  /// Widest the dial may get, so it does not stretch on a wide card.
  final double maxWidth;

  const _SentimentGauge({
    required this.value,
    this.height = 132,
    this.maxWidth = 240,
  });

  /// Sits at neutral on first paint and sweeps to the reading, which reads as
  /// the gauge settling rather than as a value filling up from fear.
  static const double _restingValue = 50;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;
    final reading = value;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // Without a reading the scale is still drawn, but dimmed: it shows what the
    // card will measure without pretending a value is there.
    final strength = reading == null ? 0.4 : 1.0;
    final bandColors = [
      _bandColor(
        context,
        MarketSentimentBand.extremeFear,
      ).withValues(alpha: 0.85 * strength),
      _bandColor(
        context,
        MarketSentimentBand.fear,
      ).withValues(alpha: 0.45 * strength),
      cs.onSurfaceVariant.withValues(alpha: 0.45 * strength),
      _bandColor(
        context,
        MarketSentimentBand.greed,
      ).withValues(alpha: 0.45 * strength),
      _bandColor(
        context,
        MarketSentimentBand.extremeGreed,
      ).withValues(alpha: 0.85 * strength),
    ];

    final gauge = SizedBox(
      height: height,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: TweenAnimationBuilder<double>(
            tween: Tween(
              begin: reduceMotion
                  ? (reading ?? _restingValue).toDouble()
                  : _restingValue,
              end: (reading ?? _restingValue).toDouble(),
            ),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, animated, _) => Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _GaugePainter(
                    colors: bandColors,
                    value: reading == null ? null : animated,
                    markerColor: cs.onSurface,
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          reading?.toString() ?? '\u2014',
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontSize: reading == null ? 26 : 34,
                            letterSpacing: -1,
                            height: 1,
                            color: reading == null
                                ? cs.onSurfaceVariant
                                : cs.onSurface,
                          ),
                        ),
                        if (reading != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            '/100',
                            textDirection: TextDirection.ltr,
                            style: AppThemes.mono(
                              10,
                              cs.onSurfaceVariant,
                              letterSpacing: 1.6,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Semantics(
      label: reading == null
          ? l10n.insightsSentimentUnavailable
          : '$reading / 100',
      child: ExcludeSemantics(
        // A value scale reads low to high the same way in every direction, so
        // the gauge stays LTR inside Arabic and Farsi layouts.
        child: Directionality(textDirection: TextDirection.ltr, child: gauge),
      ),
    );
  }
}

/// The band name as a hairline chip in the band's own colour.
///
/// Small labels skip tinted fills in this app, because a 10% hue fill lifts the
/// surface under the label and drops it below 4.5:1 in the light theme.
class _BandChip extends StatelessWidget {
  final MarketSentimentBand band;

  const _BandChip({required this.band});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = _bandColor(context, band);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_bandIcon(band), size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            _bandLabel(l10n, band),
            style: AppThemes.mono(10, color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SentimentSkeleton extends StatelessWidget {
  const _SentimentSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ShimmerLoading(width: 220, height: 120, borderRadius: 12),
        SizedBox(height: context.spacing.sm),
        const ShimmerLoading(width: 110, height: 12, borderRadius: 4),
      ],
    );
  }
}

class _GaugePainter extends CustomPainter {
  final List<Color> colors;
  final double? value;
  final Color markerColor;

  const _GaugePainter({
    required this.colors,
    required this.value,
    required this.markerColor,
  });

  /// Band edges as percentages of the scale, in order.
  static const List<double> _stops = [0, 25, 45, 55, 75, 100];

  /// Gap between bands, in degrees, so the scale reads as five steps.
  static const double _gapDegrees = 1.4;

  /// Room above the ring for the needle to clear it.
  static const double _ringInset = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 1);
    final radius = math.min(size.width / 2 - 2, size.height - 2) - _ringInset;
    if (radius <= 0) return;

    final outer = Rect.fromCircle(center: center, radius: radius);
    final inner = Rect.fromCircle(center: center, radius: radius * 0.70);
    final gap = _gapDegrees / 180;

    for (
      var index = 0;
      index < colors.length && index + 1 < _stops.length;
      index++
    ) {
      final from = _stops[index] / 100 + gap;
      final to = _stops[index + 1] / 100 - gap;
      if (to <= from) continue;

      // Each band is a filled slice of the ring: out along the outer arc, in
      // along the inner arc, closed by the two radial edges.
      final path = Path()
        ..arcTo(outer, from * math.pi - math.pi, (to - from) * math.pi, true)
        ..arcTo(inner, to * math.pi - math.pi, -(to - from) * math.pi, false)
        ..close();

      canvas.drawPath(path, Paint()..color = colors[index]);
    }

    final reading = value;
    if (reading == null) return;

    // A rounded tick riding on the ring, not a needle sweeping across the
    // figure: it straddles the band so it stays visible over both a band and the
    // gap between two bands.
    final angle = reading.clamp(0, 100) / 100 * math.pi - math.pi;
    final direction = Offset(math.cos(angle), math.sin(angle));

    canvas.drawLine(
      center + direction * (radius * 0.9),
      center + direction * (radius + 12),
      Paint()
        ..color = markerColor
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.markerColor != markerColor ||
      !listEquals(oldDelegate.colors, colors);
}

Color _bandColor(BuildContext context, MarketSentimentBand band) {
  if (band.isFear) return AppThemes.negativeColor(context);
  if (band.isGreed) return AppThemes.positiveColor(context);
  return Theme.of(context).colorScheme.onSurfaceVariant;
}

IconData _bandIcon(MarketSentimentBand band) {
  if (band.isFear) return Icons.ac_unit_rounded;
  if (band.isGreed) return Icons.local_fire_department_rounded;
  return Icons.remove_rounded;
}

String _bandLabel(AppLocalizations l10n, MarketSentimentBand band) =>
    switch (band) {
      MarketSentimentBand.extremeFear => l10n.insightsSentimentExtremeFear,
      MarketSentimentBand.fear => l10n.insightsSentimentFear,
      MarketSentimentBand.neutral => l10n.insightsSentimentNeutral,
      MarketSentimentBand.greed => l10n.insightsSentimentGreed,
      MarketSentimentBand.extremeGreed => l10n.insightsSentimentExtremeGreed,
    };

/// The band said as a fact about the crowd, not as a step of a formula.
String _bandMeaning(
  AppLocalizations l10n,
  MarketSentimentBand band,
) => switch (band) {
  MarketSentimentBand.extremeFear => l10n.insightsSentimentExtremeFearMeaning,
  MarketSentimentBand.fear => l10n.insightsSentimentFearMeaning,
  MarketSentimentBand.neutral => l10n.insightsSentimentNeutralMeaning,
  MarketSentimentBand.greed => l10n.insightsSentimentGreedMeaning,
  MarketSentimentBand.extremeGreed => l10n.insightsSentimentExtremeGreedMeaning,
};
