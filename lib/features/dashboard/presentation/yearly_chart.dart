import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class _YearData {
  final int year;
  final double pctChange;
  final double fiatDelta;
  _YearData(this.year, this.pctChange, this.fiatDelta);

  String get tooltipLabel {
    final sign = pctChange >= 0 ? '+' : '';
    final fiatFormatted = NumberFormat.compactCurrency(symbol: '\$').format(fiatDelta.abs());
    final pctFormatted = '$sign${pctChange.toStringAsFixed(1)}%';
    return '$pctFormatted (${pctChange >= 0 ? '+' : '-'}$fiatFormatted)';
  }
}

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

    final yearlyData = <_YearData>[];
    final sorted = List<ChartSpotDto>.from(spots)..sort((a, b) => a.date.compareTo(b.date));

    int? prevYear;
    double? yearStartValue;
    int? currentYear;

    for (int i = 0; i < sorted.length; i++) {
      final spot = sorted[i];
      final year = spot.date.year;

      if (currentYear != year) {
        if (prevYear != null && yearStartValue != null) {
          final endVal = sorted[i - 1].portfolioValue.amount;
          final fiatDelta = endVal - yearStartValue;
          final pct = yearStartValue > 0 ? (fiatDelta / yearStartValue * 100) : 0.0;
          yearlyData.add(_YearData(prevYear, pct, fiatDelta));
        }
        prevYear = currentYear;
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

    if (yearlyData.isEmpty) return const SizedBox.shrink();

    if (yearlyData.length > 5) {
      yearlyData.removeRange(0, yearlyData.length - 5);
    }

    final maxAbs = yearlyData.fold<double>(
        0, (m, y) => y.fiatDelta.abs() > m ? y.fiatDelta.abs() : m);
    if (maxAbs == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.glassCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(l10n.yearlyPerformance,
                  style: context.theme.textTheme.titleMedium),
              const Spacer(),
              Tooltip(
                message: l10n.netGainsLossesPerYear,
                child: Icon(Icons.info_outline,
                    size: 16,
                    color: context.theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              height: 170,
              child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.center,
                groupsSpace: 2,
                maxY: maxAbs * 1.35,
                minY: -maxAbs * 0.5,
                barTouchData: BarTouchData(
                  touchCallback: onYearTap != null
                      ? (event, response) {
                          if (response?.spot != null && event is FlTapUpEvent) {
                            final i = response!.spot!.touchedBarGroupIndex;
                            if (i >= 0 && i < yearlyData.length) {
                              onYearTap!(yearlyData[i].year);
                            }
                          }
                        }
                      : null,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) =>
                        context.theme.colorScheme.surface,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final y = yearlyData[groupIndex];
                      return BarTooltipItem(
                        '${y.year}\n${y.tooltipLabel}',
                        context.theme.textTheme.titleSmall?.copyWith(fontSize: 13) ?? const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= yearlyData.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('${yearlyData[i].year}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(yearlyData.length, (i) {
                  final y = yearlyData[i];
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: y.fiatDelta,
                        color: y.pctChange >= 0
                            ? AppThemes.success
                            : AppThemes.error,
                        width: 40,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(3)),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: 0,
                          color: Colors.transparent,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          ),
        ],
      ),
    );
  }
}
