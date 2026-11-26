import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';

class ChartService {
  static const Map<String, Duration> timeIntervals = {
    '1W': Duration(days: 7),
    '1M': Duration(days: 30),
    '3M': Duration(days: 90),
    '6M': Duration(days: 180),
    '1Y': Duration(days: 365),
    '2Y': Duration(days: 730),
    'Max': Duration(days: 99999),
  };

  static const Map<String, int> periodLabelCounts = {
    '1M': 4,
    '3M': 3,
    '6M': 6,
    '1Y': 12,
  };

  static List<T> filterByPeriod<T>(
    List<T> data,
    String Function(T) dateExtractor,
    String period,
  ) {
    if (period == 'Max' || period == '1Y' || period == '2Y') return data;
    final duration = timeIntervals[period] ?? const Duration(days: 30);
    final cutoff = DateTime.now().subtract(duration);
    return data.where((item) {
      final date = DateTime.tryParse(dateExtractor(item));
      return date != null && date.isAfter(cutoff);
    }).toList();
  }

  static LineChart buildLineChart({
    required List<FlSpot> spots,
    required double delta,
    required BuildContext context,
    String Function(int index)? bottomLabel,
    int bottomLabelInterval = 1,
    bool showTouchIndicators = true,
    String Function(int index)? tooltipText,
  }) {
    final chartColor = delta >= 0 ? AppThemes.success : AppThemes.error;
    final theme = Theme.of(context);

    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: chartColor,
            barWidth: 2.5,
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  chartColor.withValues(alpha: 0.2),
                  chartColor.withValues(alpha: 0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            dotData: const FlDotData(show: false),
          ),
        ],
        borderData: FlBorderData(show: false),
        titlesData: bottomLabel != null
            ? FlTitlesData(
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24,
                    interval: bottomLabelInterval.toDouble(),
                    getTitlesWidget: (value, _) {
                      final index = value.toInt();
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          bottomLabel(index),
                          style: const TextStyle(
                            fontSize: 10,
                            fontFamily: 'monospace',
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              )
            : const FlTitlesData(show: false),
        gridData: const FlGridData(show: false),
        lineTouchData: LineTouchData(
          getTouchedSpotIndicator:
              (LineChartBarData barData, List<int> spotIndexes) {
                return spotIndexes.map((index) {
                  return TouchedSpotIndicatorData(
                    showTouchIndicators
                        ? FlLine(
                            color: chartColor,
                            strokeWidth: 1,
                            dashArray: const [4, 2],
                          )
                        : const FlLine(
                            color: Colors.transparent,
                            strokeWidth: 0,
                          ),
                    FlDotData(
                      show: showTouchIndicators,
                      getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                        radius: 4,
                        color: showTouchIndicators
                            ? chartColor
                            : Colors.transparent,
                        strokeWidth: 0,
                      ),
                    ),
                  );
                }).toList();
              },
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (barSpots) {
              if (tooltipText == null) return [];
              return barSpots.map((spot) {
                return LineTooltipItem(
                  tooltipText(spot.spotIndex),
                  theme.textTheme.titleMedium!,
                );
              }).toList();
            },
            getTooltipColor: (_) => theme.colorScheme.surface,
          ),
        ),
      ),
    );
  }
}
