import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/dashboard/presentation/metric_card.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_value_card.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_value_chart.dart';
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

  String? selectedTimeInterval;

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

    for (var element in state.spots) {
      spots.add(FlSpot(
        element.date.millisecondsSinceEpoch.toDouble(),
        element.portfolioValue,
      ));
    }

    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: Theme.of(context).colorScheme.primary,
            barWidth: 2,
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary.withAlpha(90),
                  Theme.of(context).colorScheme.primary.withAlpha(80),
                  Theme.of(context).colorScheme.primary.withAlpha(70),
                  Theme.of(context).colorScheme.primary.withAlpha(60),
                  Theme.of(context).colorScheme.primary.withAlpha(50),
                  Theme.of(context).colorScheme.primary.withAlpha(40),
                  Theme.of(context).colorScheme.primary.withAlpha(30),
                  Theme.of(context).colorScheme.primary.withAlpha(20),
                  Theme.of(context).colorScheme.primary.withAlpha(10),
                  Theme.of(context).colorScheme.primary.withAlpha(0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              // color: Theme.of(context).colorScheme.secondary.withOpacity(0.3),
            ),
            dotData: FlDotData(show: true),
          ),
        ],
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          show: true,
          topTitles: AxisTitles(),
          rightTitles: AxisTitles(),
          bottomTitles: AxisTitles(
            drawBelowEverything: false,
          ),
        ),
        gridData: FlGridData(show: false),
      ),
    );
  }
}
