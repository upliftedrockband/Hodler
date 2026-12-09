import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/dashboard/domain/portfolio/yearly_performance_dto.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class YearlyPerformanceChart extends StatelessWidget {
  /// Upper bound for a bar so a portfolio with one or two years still reads as
  /// a slim instrument instead of two full-width slabs.
  static const double _maxBarWidth = 36;

  final List<YearlyPerformanceDto> years;
  final void Function(int year)? onYearTap;

  /// Masks the bars: their relative heights expose the portfolio's performance
  /// even without printed figures.
  final bool valuesHidden;

  const YearlyPerformanceChart({
    super.key,
    required this.years,
    this.onYearTap,
    this.valuesHidden = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (years.isEmpty) return const SizedBox.shrink();

    final yearlyData = years;
    if (yearlyData.isEmpty) return const SizedBox.shrink();

    final maxPos = yearlyData
        .where((y) => y.fiatDelta > 0)
        .fold<double>(0, (m, y) => y.fiatDelta > m ? y.fiatDelta : m);
    final maxNeg = yearlyData
        .where((y) => y.fiatDelta < 0)
        .fold<double>(
          0,
          (m, y) => y.fiatDelta.abs() > m ? y.fiatDelta.abs() : m,
        );

    if (maxPos == 0 && maxNeg == 0) return const SizedBox.shrink();

    final outline = Theme.of(context).colorScheme.outline;
    const barAreaH = 224.0;
    const barMinH = 4.0;
    final totalRange = maxPos + maxNeg;
    final hasGains = maxPos > 0;
    final hasLosses = maxNeg > 0;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: context.institutionalZincCard,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        l10n.yearlyPerformance,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w600,
                              // Explicit line height so the card's intrinsic
                              // height matches its laid-out height when the
                              // Arabic/Farsi fallback font is in use.
                              height: 1.25,
                            ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Tooltip(
                      message: l10n.netGainsLossesPerYear,
                      child: Icon(
                        Icons.info_outline,
                        size: 14,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),
              _LegendDot(
                color: AppThemes.positiveColor(context),
                label: l10n.gain,
              ),
              const SizedBox(width: 12),
              _LegendDot(
                color: AppThemes.negativeColor(context),
                label: l10n.loss,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.netGainsLossesPerYear,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            key: const ValueKey('yearly-plot'),
            height: barAreaH,
            child: valuesHidden
                ? const PrivacyPlaceholder(height: barAreaH)
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final availH = constraints.maxHeight;

                      // A lone gain or loss has no counterpart to scale
                      // against, so the baseline settles mid-card and the bar
                      // reads as a measured column instead of a slab spanning
                      // the whole chart. Mixed years keep their proportional
                      // split, with headroom on both sides for the readout.
                      final posRatio = hasGains && hasLosses
                          ? (maxPos / totalRange).clamp(0.2, 0.8)
                          : 0.5;
                      final posSpace = (availH * posRatio).clamp(
                        barMinH,
                        availH - barMinH - 1,
                      );
                      final negSpace = (availH - posSpace - 1).clamp(
                        0.0,
                        availH,
                      ); // 1px baseline

                      // Slim, constant-width columns: a portfolio with one or
                      // two years gets one measured bar centred in its card,
                      // not a bar stretched across the whole width. The
                      // proportional width only takes over once a long ledger
                      // crowds the row.
                      final slotWidth =
                          constraints.maxWidth / yearlyData.length;
                      final barWidth = math.max(
                        3.0,
                        math.min(_maxBarWidth, slotWidth * 0.62),
                      );
                      // Keep the tap and hover area usable even though the
                      // painted column stays slim.
                      final touchWidth = math.max(
                        barWidth,
                        math.min(48.0, slotWidth),
                      );
                      final barRadius = math.min(
                        context.radii.sm,
                        barWidth / 2,
                      );

                      return Column(
                        children: [
                          SizedBox(
                            height: posSpace,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: yearlyData.map((y) {
                                final absVal = y.fiatDelta.abs();
                                final barH = hasGains
                                    ? (absVal / maxPos * posSpace).clamp(
                                        barMinH,
                                        posSpace,
                                      )
                                    : 0.0;
                                return Expanded(
                                  child: y.fiatDelta > 0
                                      ? Align(
                                          alignment: Alignment.bottomCenter,
                                          child: _Bar(
                                            key: ValueKey(
                                              'yearly-bar-${y.year}',
                                            ),
                                            year: y.year,
                                            percentageChange:
                                                y.percentageChange,
                                            height: barH,
                                            width: barWidth,
                                            touchWidth: touchWidth,
                                            radius: barRadius,
                                            isPositive: true,
                                            onTap: onYearTap != null
                                                ? () => onYearTap!(y.year)
                                                : null,
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                );
                              }).toList(),
                            ),
                          ),
                          Container(
                            key: const ValueKey('yearly-baseline'),
                            height: 1,
                            color: outline,
                          ),
                          SizedBox(
                            height: negSpace,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: yearlyData.map((y) {
                                final absVal = y.fiatDelta.abs();
                                final barH = hasLosses
                                    ? (absVal / maxNeg * negSpace).clamp(
                                        barMinH,
                                        negSpace,
                                      )
                                    : 0.0;
                                return Expanded(
                                  child: y.fiatDelta < 0
                                      ? Align(
                                          alignment: Alignment.topCenter,
                                          child: _Bar(
                                            key: ValueKey(
                                              'yearly-bar-${y.year}',
                                            ),
                                            year: y.year,
                                            percentageChange:
                                                y.percentageChange,
                                            height: barH,
                                            width: barWidth,
                                            touchWidth: touchWidth,
                                            radius: barRadius,
                                            isPositive: false,
                                            onTap: onYearTap != null
                                                ? () => onYearTap!(y.year)
                                                : null,
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
          const SizedBox(height: 10),
          // The label row needs its width to decide between four- and
          // two-digit years, but the wide dashboard lays this card out inside
          // an IntrinsicHeight row. A tight height makes the SizedBox answer
          // the intrinsic query itself instead of asking the LayoutBuilder,
          // which would throw "does not support returning intrinsic
          // dimensions". The height matches the 11sp/1.4 line it holds.
          SizedBox(
            height: 16,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Four mono digits need roughly 27px; below that they wrap, so
                // a long ledger switches to the two-digit year instead.
                final compact = constraints.maxWidth / yearlyData.length < 30;
                return Row(
                  children: yearlyData.map((y) {
                    return Expanded(
                      child: Center(
                        child: Text(
                          compact
                              ? (y.year % 100).toString().padLeft(2, '0')
                              : '${y.year}',
                          style: AppThemes.mono(
                            11,
                            Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Places the readout just above the bar's top edge. The default Tooltip
/// placement centres on the target, which would bury the callout inside a tall
/// bar; this keeps it in the empty space above the bar instead.
Offset _positionAboveBar(TooltipPositionContext context) {
  const edge = 8.0;
  const gutter = 16.0;
  final topEdge = context.target.dy - context.targetSize.height / 2;
  final bottomEdge = context.target.dy + context.targetSize.height / 2;
  var top = topEdge - context.verticalOffset - context.tooltipSize.height;
  if (top < edge) {
    top = bottomEdge + context.verticalOffset;
  }
  // Stay inside the page gutter so the chip never hangs off a narrow screen.
  final maxLeft =
      context.overlaySize.width - context.tooltipSize.width - gutter;
  final left = (context.target.dx - context.tooltipSize.width / 2).clamp(
    gutter,
    maxLeft < gutter ? gutter : maxLeft,
  );
  return Offset(left, top);
}

class _Bar extends StatelessWidget {
  final int year;
  final double percentageChange;
  final double height;
  final double width;

  /// The interactive area, which stays at a usable size even when the painted
  /// column is slim.
  final double touchWidth;
  final double radius;
  final bool isPositive;
  final VoidCallback? onTap;

  const _Bar({
    super.key,
    required this.year,
    required this.percentageChange,
    required this.height,
    required this.width,
    required this.touchWidth,
    required this.radius,
    required this.isPositive,
    this.onTap,
  });

  /// The backend's year-over-year percentage, signed and locale-formatted.
  String _percentageLabel(BuildContext context) {
    final formatted = NumberFormat.decimalPercentPattern(
      locale: Localizations.localeOf(context).toLanguageTag(),
      decimalDigits: 2,
    ).format(percentageChange / 100);
    return percentageChange > 0 ? '+$formatted' : formatted;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = isPositive
        ? AppThemes.success.withValues(alpha: 0.7)
        : AppThemes.error.withValues(alpha: 0.7);
    final accent = isPositive ? AppThemes.success : AppThemes.error;

    // The readout is a dark instrument chip in both themes, so the gain/loss
    // accent keeps the contrast it has on the dark base.
    final chipColor = isDark
        ? Color.alphaBlend(
            theme.colorScheme.onSurface.withValues(alpha: 0.08),
            theme.colorScheme.surface,
          )
        : theme.colorScheme.inverseSurface;
    final chipLabelColor = isDark
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.onInverseSurface.withValues(alpha: 0.72);

    // The surrounding Row aligns the bar to the baseline: positive bars end at the
    // baseline, negative bars start at it. The bar itself must keep its intrinsic
    // height instead of expanding to the full half of the chart.
    return Tooltip(
      // Hovering with a mouse shows the readout without a press; on touch this
      // trigger mode waits for a long press. A tap still opens the year.
      triggerMode: TooltipTriggerMode.longPress,
      richMessage: TextSpan(
        children: [
          TextSpan(
            text: '$year \u00B7 ',
            style: TextStyle(
              fontFamily: AppThemes.fontFamily,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.6,
              color: chipLabelColor,
            ),
          ),
          TextSpan(
            text: _percentageLabel(context),
            style: AppThemes.mono(
              12,
              accent,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
      textStyle: const TextStyle(
        fontFamily: AppThemes.fontFamily,
        fontSize: 12,
        height: 1.2,
      ),
      decoration: BoxDecoration(
        color: chipColor,
        borderRadius: BorderRadius.circular(context.radii.sm),
        border: isDark
            ? Border.all(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.14),
              )
            : null,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: context.spacing.md,
        vertical: context.spacing.xs + 2,
      ),
      preferBelow: false,
      verticalOffset: 8,
      positionDelegate: _positionAboveBar,
      waitDuration: const Duration(milliseconds: 150),
      showDuration: const Duration(seconds: 3),
      ignorePointer: true,
      child: SizedBox(
        height: height,
        width: touchWidth,
        child: Center(
          child: SizedBox(
            width: width,
            height: height,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                hoverColor: color.withValues(alpha: 0.3),
                splashColor: color.withValues(alpha: 0.5),
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: isPositive
                        ? BorderRadius.vertical(top: Radius.circular(radius))
                        : BorderRadius.vertical(
                            bottom: Radius.circular(radius),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
