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

    final maxAbs = yearlyData.fold<double>(
        0, (m, y) => y.fiatDelta.abs() > m ? y.fiatDelta.abs() : m);
    if (maxAbs == 0) return const SizedBox.shrink();

    final outline = Theme.of(context).colorScheme.outline;
    const barMinH = 4.0;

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
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF1F5F9),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.info_outline,
                      size: 14,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.4),
                    ),
                  ],
                ),
              ),
              _LegendDot(color: AppThemes.success, label: 'Gain'),
              const SizedBox(width: 12),
              _LegendDot(color: AppThemes.error, label: 'Loss'),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.netGainsLossesPerYear,
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 224,
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final availH = constraints.maxHeight - barMinH;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: yearlyData.map((y) {
                          final frac =
                              (y.fiatDelta.abs() / maxAbs).clamp(0.0, 1.0);
                          final barH = frac * availH + barMinH;
                          final isPositive = y.fiatDelta >= 0;
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: _Bar(
                                height: barH,
                                isPositive: isPositive,
                                onTap: onYearTap != null
                                    ? () => onYearTap!(y.year)
                                    : null,
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 2),
                Container(height: 1, color: outline),
                const SizedBox(height: 10),
                Row(
                  children: yearlyData.map((y) {
                    return Expanded(
                      child: Center(
                        child: Text(
                          '${y.year}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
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

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: color.withValues(alpha: 0.15),
        splashColor: color.withValues(alpha: 0.3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              height: height,
              width: double.infinity,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ),
          ],
        ),
      ),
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
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
            color: Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }
}
