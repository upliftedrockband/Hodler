import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:hodler/l10n/app_localizations.dart';

class YearlyPerformanceChart extends StatelessWidget {
  final List<ChartSpotDto> spots;
  final void Function(int year)? onYearTap;

  const YearlyPerformanceChart({
    super.key,
    required this.spots,
    this.onYearTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (spots.isEmpty) return const SizedBox.shrink();

    final yearlyData = _computeYearlyData();
    if (yearlyData.isEmpty) return const SizedBox.shrink();

    final maxPos = yearlyData
        .where((y) => y.fiatDelta > 0)
        .fold<double>(0, (m, y) => y.fiatDelta > m ? y.fiatDelta : m);
    final maxNeg = yearlyData
        .where((y) => y.fiatDelta < 0)
        .fold<double>(0, (m, y) => y.fiatDelta.abs() > m ? y.fiatDelta.abs() : m);

    if (maxPos == 0 && maxNeg == 0) return const SizedBox.shrink();

    final outline = Theme.of(context).colorScheme.outline;
    const barAreaH = 224.0;
    const barMinH = 4.0;
    final totalRange = maxPos + maxNeg;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppThemes.surfaceDark
            : AppThemes.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: outline),
      ),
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
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Tooltip(
                      message: l10n.netGainsLossesPerYear,
                      child: Icon(
                        Icons.info_outline,
                        size: 14,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),
              _LegendDot(color: AppThemes.success, label: l10n.gain),
              const SizedBox(width: 12),
              _LegendDot(color: AppThemes.error, label: l10n.loss),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.netGainsLossesPerYear,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: barAreaH,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availH = constraints.maxHeight;
                final posRatio =
                    totalRange > 0 ? maxPos / totalRange : 0.5;
                final posSpace =
                    (availH * posRatio).clamp(barMinH, availH - barMinH - 1);
                final negSpace = (availH - posSpace - 1).clamp(0.0, availH); // 1px baseline

                return Column(
                  children: [
                    SizedBox(
                      height: posSpace,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: yearlyData.map((y) {
                          final absVal = y.fiatDelta.abs();
                          final barH = maxPos > 0
                              ? (absVal / maxPos * posSpace)
                                  .clamp(barMinH, posSpace)
                              : 0.0;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: y.fiatDelta > 0
                                  ? _Bar(
                                      height: barH,
                                      isPositive: true,
                                      onTap: onYearTap != null
                                          ? () => onYearTap!(y.year) : null,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Container(height: 1, color: outline),
                    SizedBox(
                      height: negSpace,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: yearlyData.map((y) {
                          final absVal = y.fiatDelta.abs();
                          final barH = maxNeg > 0
                              ? (absVal / maxNeg * negSpace)
                                  .clamp(barMinH, negSpace)
                              : 0.0;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: y.fiatDelta < 0
                                  ? _Bar(
                                      height: barH,
                                      isPositive: false,
                                      onTap: onYearTap != null
                                          ? () => onYearTap!(y.year) : null,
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
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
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

  List<_YearData> _computeYearlyData() {
    final yearlyData = <_YearData>[];
    final sorted = List<ChartSpotDto>.from(spots)
      ..sort((a, b) => a.date.compareTo(b.date));
    int? currentYear;
    double? yearStartValue;
    for (int i = 0; i < sorted.length; i++) {
      final spot = sorted[i];
      final year = spot.date.year;
      if (currentYear != year) {
        if (currentYear != null && yearStartValue != null) {
          final endVal = sorted[i - 1].portfolioValue.amount;
          final fiatDelta = endVal - yearStartValue;
          final pct =
              yearStartValue > 0 ? (fiatDelta / yearStartValue * 100) : 0.0;
          yearlyData.add(_YearData(currentYear, pct, fiatDelta));
        }
        currentYear = year;
        yearStartValue = spot.portfolioValue.amount;
      }
    }
    if (currentYear != null && yearStartValue != null) {
      final endVal = sorted.last.portfolioValue.amount;
      final fiatDelta = endVal - yearStartValue;
      final pct = yearStartValue > 0 ? (fiatDelta / yearStartValue * 100) : 0.0;
      yearlyData.add(_YearData(currentYear, pct, fiatDelta));
    }
    if (yearlyData.length > 5) {
      yearlyData.removeRange(0, yearlyData.length - 5);
    }
    return yearlyData;
  }
}

class _Bar extends StatelessWidget {
  final double height;
  final bool isPositive;
  final VoidCallback? onTap;

  const _Bar({required this.height, required this.isPositive, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = isPositive
        ? AppThemes.success.withValues(alpha: 0.7)
        : AppThemes.error.withValues(alpha: 0.7);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            hoverColor: color.withValues(alpha: 0.3),
            splashColor: color.withValues(alpha: 0.5),
            child: Container(
              height: height,
              width: double.infinity,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _YearData {
  final int year;
  final double pctChange;
  final double fiatDelta;
  _YearData(this.year, this.pctChange, this.fiatDelta);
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
