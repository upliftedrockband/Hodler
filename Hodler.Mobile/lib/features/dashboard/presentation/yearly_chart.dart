import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/dashboard/domain/portfolio/yearly_performance_dto.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class YearlyPerformanceChart extends StatelessWidget {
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

    // Bar heights encode the year-over-year percentage the readout prints.
    // Scaling by the fiat delta instead made the money moved decide the height,
    // so a small percentage on a large portfolio (2026's -42.84%) outdrew a
    // larger percentage on a smaller one (2025's +51.96%) and the bars
    // disagreed with their own labels.
    // A year whose portfolio started at zero has no percentage (the backend
    // reports 0). Only when no year has one does the chart fall back to the
    // fiat delta, so such a series still gets bars instead of disappearing.
    final usesPercentage = yearlyData.any((y) => y.percentageChange != 0);
    double magnitudeOf(YearlyPerformanceDto y) =>
        usesPercentage ? y.percentageChange.abs() : y.fiatDelta.abs();

    final maxPos = yearlyData
        .where((y) => y.fiatDelta > 0)
        .fold<double>(0, (m, y) => magnitudeOf(y) > m ? magnitudeOf(y) : m);
    final maxNeg = yearlyData
        .where((y) => y.fiatDelta < 0)
        .fold<double>(0, (m, y) => magnitudeOf(y) > m ? magnitudeOf(y) : m);

    if (maxPos == 0 && maxNeg == 0) return const SizedBox.shrink();

    final outline = Theme.of(context).colorScheme.outline;
    const barAreaH = 224.0;
    const barMinH = 4.0;
    final totalRange = maxPos + maxNeg;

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
            height: barAreaH,
            child: valuesHidden
                ? const PrivacyPlaceholder(height: barAreaH)
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final availH = constraints.maxHeight;
                      final posRatio = totalRange > 0
                          ? maxPos / totalRange
                          : 0.5;
                      final posSpace = (availH * posRatio).clamp(
                        barMinH,
                        availH - barMinH - 1,
                      );
                      final negSpace = (availH - posSpace - 1).clamp(
                        0.0,
                        availH,
                      ); // 1px baseline

                      return Column(
                        children: [
                          SizedBox(
                            height: posSpace,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: yearlyData.map((y) {
                                final absVal = magnitudeOf(y);
                                final barH = maxPos > 0
                                    ? (absVal / maxPos * posSpace).clamp(
                                        barMinH,
                                        posSpace,
                                      )
                                    : 0.0;
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: y.fiatDelta > 0
                                        ? _Bar(
                                            key: ValueKey(
                                              'yearly-bar-${y.year}',
                                            ),
                                            year: y.year,
                                            percentageChange:
                                                y.percentageChange,
                                            height: barH,
                                            isPositive: true,
                                            onTap: onYearTap != null
                                                ? () => onYearTap!(y.year)
                                                : null,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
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
                                final absVal = magnitudeOf(y);
                                final barH = maxNeg > 0
                                    ? (absVal / maxNeg * negSpace).clamp(
                                        barMinH,
                                        negSpace,
                                      )
                                    : 0.0;
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: y.fiatDelta < 0
                                        ? _Bar(
                                            key: ValueKey(
                                              'yearly-bar-${y.year}',
                                            ),
                                            year: y.year,
                                            percentageChange:
                                                y.percentageChange,
                                            height: barH,
                                            isPositive: false,
                                            onTap: onYearTap != null
                                                ? () => onYearTap!(y.year)
                                                : null,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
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
          Row(
            children: yearlyData.map((y) {
              return Expanded(
                child: Center(
                  child: Text(
                    '${y.year}',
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
  final bool isPositive;
  final VoidCallback? onTap;

  const _Bar({
    super.key,
    required this.year,
    required this.percentageChange,
    required this.height,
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
        width: double.infinity,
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
                    ? const BorderRadius.vertical(top: Radius.circular(4))
                    : const BorderRadius.vertical(bottom: Radius.circular(4)),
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
