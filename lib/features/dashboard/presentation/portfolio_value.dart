import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:identity_demo/features/dashboard/presentation/metric_card.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_value_card.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/content_wrapper.dart';
import '../../../core/widgets/filter_choice_chip.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/section_header.dart';
import '../application/portfolio_bloc.dart';
import '../application/portfolio_event.dart';
import '../application/portfolio_state.dart';
import 'package:intl/intl.dart';

class PortfolioValue extends StatefulWidget {
  PortfolioValue({super.key});

  @override
  State<PortfolioValue> createState() => _PortfolioValueState();
}

class _PortfolioValueState extends State<PortfolioValue> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return getIt<PortfolioBloc>()..add(LoadPortfolioChart());
      },
      child: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: _buildPortfolioBloc,
      ),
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
            // _buildPortfolioValueSection(context, state),
            ContentWrapper(
              backgroundColor: theme.colorScheme.surfaceTint,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // PortfolioValueCard(portfolioInfo: state.portfolioInfo),
                  separator,
                  _buildPortfolioValueChart(context, state),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (state is PortfolioError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${state.message}'),
        ),
      );
      return Center();
    } else {
      return Center();
    }
  }

  Widget _buildPortfolioValueSection(
    BuildContext context,
    PortfolioChartLoaded state,
  ) {
    // TODO: Adjust the PortfolioValueCard to use the PortfolioChartLoaded state
    var summary = state.spots;
    const separator = SizedBox(height: 16);
    var theme = Theme.of(context);

    return ContentWrapper(
      backgroundColor: theme.colorScheme.surfaceTint,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // PortfolioValueCard(spots: summary),
          separator,
          _buildPortfolioValueChart(context, state),
        ],
      ),
    );
  }

  String? selectedTimeInterval = 'Max';

  Widget _buildPortfolioValueChart(BuildContext context, PortfolioState state) {
    const timeIntervals = ['1D', '1M', '6M', '1Y', '3Y', 'Max'];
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
          children: timeIntervals.map((value) {
            return ChoiceChip(
              showCheckmark: false,
              label: Text(value),
              selected: selectedTimeInterval == value,
              onSelected: (selected) {
                setState(() {
                  selectedTimeInterval = selected ? value : null;
                });
              },
              selectedColor: Theme.of(context).colorScheme.secondary,
              labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFamily: 'Inter',
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontSize: 12,
                    letterSpacing: 0.0,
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
    var data = state.spots;

    for (var element in data) {
      spots.add(FlSpot(
        element.date.millisecondsSinceEpoch.toDouble(),
        element.portfolioValue.amount,
      ));
    }

    var theme = Theme.of(context);
    var chartColor =
        data.last.portfolioValue.amount - data.first.portfolioValue.amount >= 0
            ? theme.colorScheme.primary
            : theme.colorScheme.error;

    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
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
            getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
              return touchedBarSpots.map((barSpot) {
                final spot = data[barSpot.spotIndex];
                return LineTooltipItem(
                  '',
                  theme.textTheme.bodyMedium!,
                  children: [
                    TextSpan(
                      text: '${NumberFormat.simpleCurrency(
                        name: spot.portfolioValue.fiatCurrency.symbol,
                        decimalDigits: 2,
                      ).format(spot.portfolioValue.amount)}\n',
                      style: theme.textTheme.titleMedium,
                    ),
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
