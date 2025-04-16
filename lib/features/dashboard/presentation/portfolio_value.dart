import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/utils/global_constants.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:identity_demo/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_value_card.dart';
import '../../../core/widgets/content_wrapper.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../application/portfolio/portfolio_bloc.dart';
import 'package:intl/intl.dart';

class PortfolioValue extends StatefulWidget {
  const PortfolioValue({super.key});

  @override
  State<PortfolioValue> createState() => _PortfolioValueState();
}

class _PortfolioValueState extends State<PortfolioValue> {
  List<ChartSpotDto> _spotsData = [];
  DateTime _intervalStart = GlobalConstants.bitcoinWhitePaperPublicationDate;
  Duration? selectedTimeInterval = timeIntervals['Max'];

  get portfolioValueDelta => _spotsData.isEmpty
      ? 0.0
      : _spotsData.last.portfolioValue.amount -
          _spotsData.first.portfolioValue.amount;

  get roiPercentageOfSelectedInterval => _spotsData.isEmpty
      ? 0.0
      : portfolioValueDelta / _spotsData.first.portfolioValue.amount * 100;

  static Map<String, Duration> timeIntervals = {
    '1M': Duration(days: 30),
    '6M': Duration(days: 180),
    '1Y': Duration(days: 365),
    '3Y': Duration(days: 1095),
    'Max': DateTime.now()
        .difference(GlobalConstants.bitcoinWhitePaperPublicationDate),
  };

  @override
  Widget build(BuildContext context) {
    return BlocListener<PortfolioBloc, PortfolioState>(
      listener: (BuildContext context, PortfolioState state) {
        if (state is PortfolioLoading) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Loading...')));
        } else if (state is PortfolioError) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Error: ${state.message}')));
        } else {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          setState(() {});
        }
      },
      child: _buildPortfolioBloc(context, context.read<PortfolioBloc>().state),
    );
  }

  Widget _buildPortfolioBloc(context, state) {
    if (state is PortfolioLoading) {
      return LoadingIndicator();
    } else if (state is PortfolioChartLoaded) {
      const separator = SizedBox(height: 16);
      var theme = Theme.of(context);

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ContentWrapper(
              backgroundColor: theme.colorScheme.surfaceTint,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildPortfolioValueCard(state),
                  separator,
                  _buildPortfolioValueChart(context, state),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      return SizedBox.shrink();
    }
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
      content = LoadingIndicator();
    }

    if (state is PortfolioChartLoaded) {
      content = buildChart(context, state);
    }

    return Column(
      children: [
        SizedBox(
          width: 370,
          height: 230,
          child: content,
        ),
        SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: timeIntervals.values.map((value) {
            var theme = Theme.of(context);

            return ChoiceChip(
              showCheckmark: false,
              label: Text(timeIntervals.keys
                  .firstWhere((k) => timeIntervals[k] == value)),
              selected: selectedTimeInterval == value,
              onSelected: (selected) {
                setState(() {
                  selectedTimeInterval = selected ? value : null;
                  if (state is PortfolioChartLoaded) {
                    _intervalStart =
                        DateTime.now().subtract(selectedTimeInterval!);

                    _spotsData = state.spots
                        .where((x) => x.date.isAfter(_intervalStart))
                        .toList();
                  }
                });
              },
              selectedColor: theme.colorScheme.primary,
              labelStyle: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: 'Inter',
                color: theme.colorScheme.onPrimary,
                fontSize: 12,
                letterSpacing: 0.0,
                fontWeight: FontWeight.bold,
              ),
              backgroundColor: const Color(0x1A4CAF50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            );
          }).toList(),
        ),
      ],
    );
  }

  LineChart buildChart(BuildContext context, PortfolioChartLoaded state) {
    var spots = List<FlSpot>.empty(growable: true);
    var timeNow = DateTime.now();
    _intervalStart = timeNow.subtract(selectedTimeInterval!);
    _spotsData =
        state.spots.where((x) => x.date.isAfter(_intervalStart)).toList();

    if (_spotsData.length <= 1) {
      var portfolioValueOnIntervalStart = state.spots
          .firstWhere((x) => x.date.isBefore(_intervalStart))
          .portfolioValue;

      _spotsData.add(ChartSpotDto(
        date: _intervalStart,
        portfolioValue: portfolioValueOnIntervalStart,
      ));
    }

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

    var theme = Theme.of(context);
    var chartColor = portfolioValueDelta >= 0
        ? theme.colorScheme.primary
        : theme.colorScheme.error;

    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: chartColor,
            barWidth: 2,
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  chartColor.withAlpha(30),
                  chartColor.withAlpha(0),
                ],
                stops: const [0.5, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            dotData: FlDotData(show: true),
          ),
        ],
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(show: false),
        gridData: FlGridData(show: false),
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
                  dashArray: const [8, 2],
                ),
                FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) {
                    return FlDotCirclePainter(
                      radius: 6,
                      color: chartColor,
                      strokeWidth: 0,
                      strokeColor: chartColor,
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
                  theme.textTheme.titleMedium!,
                  children: [
                    TextSpan(
                      text: DateFormat('MMM d, y').format(spot.date),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                );
              }).toList();
            },
            getTooltipColor: (LineBarSpot barSpot) => theme.colorScheme.surface,
          ),
        ),
      ),
    );
  }
}
