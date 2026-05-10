import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/global_constants.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:hodler/features/dashboard/presentation/portfolio_value_card.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/loading_indicator.dart';

class PortfolioValue extends StatefulWidget {
  final PortfolioChartLoaded chartData;

  const PortfolioValue({
    super.key,
    required this.chartData,
  });

  @override
  State<PortfolioValue> createState() => _PortfolioValueState();
}

class _PortfolioValueState extends State<PortfolioValue> {
  final notificationService = getIt<NotificationService>();
  List<ChartSpotDto> _spotsData = [];
  DateTime _intervalStart = GlobalConstants.bitcoinWhitePaperPublicationDate;
  Duration? selectedTimeInterval = timeIntervals['Max'];

  double get portfolioValueDelta => _spotsData.isEmpty
      ? 0.0
      : _spotsData.last.portfolioValue.amount -
          _spotsData.first.portfolioValue.amount;

  double get roiPercentageOfSelectedInterval => _spotsData.isEmpty
      ? 0.0
      : portfolioValueDelta / _spotsData.first.portfolioValue.amount * 100;

  static Map<String, Duration> timeIntervals = {
    '1D': const Duration(days: 1),
    '1W': const Duration(days: 7),
    '1M': const Duration(days: 30),
    '1Y': const Duration(days: 365),
    'Max': DateTime.now()
        .difference(GlobalConstants.bitcoinWhitePaperPublicationDate),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildPortfolioValueCard(widget.chartData),
        Gaps.gap8,
        _buildPortfolioValueChart(context, widget.chartData),
      ],
    );
  }

  PortfolioValueCard _buildPortfolioValueCard(PortfolioChartLoaded state) {
    var percentage = roiPercentageOfSelectedInterval;
    if (_spotsData.isEmpty) {
      percentage = state.fiatReturnOnInvestmentPercentage;
    }
    return PortfolioValueCard(
      portfolioValueInFiat: state.portfolioValueInFiat,
      fiatReturnOnInvestmentPercentage: percentage,
    );
  }

  Widget _buildPortfolioValueChart(BuildContext context, PortfolioState state) {
    late Widget content;
    if (state is PortfolioChartLoading) {
      content = const LoadingIndicator();
    }
    if (state is PortfolioChartLoaded) {
      content = buildChart(context, state);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: AspectRatio(
              aspectRatio: UiConstants.portfolioChartAspect,
              child: content,
            ),
          ),
          const SizedBox(height: 12),
          _buildTimeframeSelector(state),
        ],
      ),
    );
  }

  Widget _buildTimeframeSelector(PortfolioState state) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: timeIntervals.values.map((value) {
          final selected = selectedTimeInterval == value;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedTimeInterval = value;
                  if (state is PortfolioChartLoaded) {
                    _intervalStart =
                        DateTime.now().subtract(selectedTimeInterval!);
                    _spotsData = state.spots
                        .where((x) => x.date.isAfter(_intervalStart))
                        .toList();
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? AppThemes.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  timeIntervals.keys.firstWhere((k) => timeIntervals[k] == value),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : context.theme.colorScheme.onSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildChart(BuildContext context, PortfolioChartLoaded state) {
    var spots = List<FlSpot>.empty(growable: true);
    var timeNow = DateTime.now();
    _intervalStart = timeNow.subtract(selectedTimeInterval!);
    _spotsData =
        state.spots.where((x) => x.date.isAfter(_intervalStart)).toList();
    _spotsData.sort((a, b) => a.date.compareTo(b.date));
    _spotsData.add(ChartSpotDto(
      date: timeNow,
      portfolioValue: state.portfolioValueInFiat,
    ));
    for (var element in _spotsData) {
      spots.add(FlSpot(
        element.date.millisecondsSinceEpoch.toDouble(),
        element.portfolioValue.amount,
      ));
    }
    var chartColor = portfolioValueDelta >= 0
        ? AppThemes.success
        : context.theme.colorScheme.error;
    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: chartColor,
            barWidth: 3,
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  chartColor.withValues(alpha: 0.25),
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
        titlesData: const FlTitlesData(show: false),
        gridData: const FlGridData(show: false),
        lineTouchData: LineTouchData(
          touchSpotThreshold: 5,
          getTouchLineStart: (_, __) => -double.infinity,
          getTouchLineEnd: (_, __) => double.infinity,
          getTouchedSpotIndicator:
              (LineChartBarData barData, List<int> spotIndexes) {
            return spotIndexes.map((spotIndex) {
              return TouchedSpotIndicatorData(
                FlLine(
                  color: chartColor,
                  strokeWidth: 1.5,
                  dashArray: const [6, 3],
                ),
                FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) {
                    return FlDotCirclePainter(
                      radius: 5,
                      color: chartColor,
                      strokeWidth: 0,
                    );
                  },
                ),
              );
            }).toList();
          },
          touchTooltipData: LineTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
              return touchedBarSpots.map((barSpot) {
                final spot = _spotsData[barSpot.spotIndex];
                return LineTooltipItem(
                  '${spot.portfolioValue.toString()}\n',
                  context.theme.textTheme.titleMedium!,
                  children: [
                    TextSpan(
                      text: FormattingService.formatChartDate(
                        spot.date,
                        Localizations.localeOf(context),
                      ),
                      style: context.theme.textTheme.bodyMedium,
                    ),
                  ],
                );
              }).toList();
            },
            getTooltipColor: (LineBarSpot barSpot) =>
                context.theme.colorScheme.surface,
          ),
        ),
      ),
    );
  }
}