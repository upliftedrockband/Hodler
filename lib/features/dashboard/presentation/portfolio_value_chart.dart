import 'package:flutter/cupertino.dart';
// import 'package:fl_chart/fl_chart.dart'; // For the chart

import '../../../core/widgets/filter_choice_chip.dart';

class PortfolioValueChart extends StatefulWidget {
  const PortfolioValueChart({super.key});

  @override
  State<PortfolioValueChart> createState() => _PortfolioValueChartState();
}

class _PortfolioValueChartState extends State<PortfolioValueChart> {
  @override
  Widget build(BuildContext context) {
    const timeIntervals = ['1D', '1M', '6M', '1Y', '3Y', 'Max'];

    return Column(
      children: [
        SizedBox(
          width: 370,
          height: 230,
          // child: LineChart(
          //   LineChartData(
          //     lineBarsData: [
          //       LineChartBarData(
          //         spots: [
          //           FlSpot(0, 1),
          //           FlSpot(1, 3),
          //           FlSpot(2, 2),
          //           FlSpot(3, 5),
          //           FlSpot(4, 4),
          //         ],
          //         isCurved: true,
          //         color: Theme.of(context).colorScheme.secondary,
          //         barWidth: 2,
          //         belowBarData: BarAreaData(
          //           show: true,
          //           color: Theme.of(context).colorScheme.secondary.withOpacity(0.3),
          //         ),
          //         dotData: FlDotData(show: false),
          //       ),
          //     ],
          //     borderData: FlBorderData(show: false),
          //     titlesData: FlTitlesData(show: false),
          //     gridData: FlGridData(show: false),
          //   ),
          // ),
        ),
        SizedBox(height: 16),
        FilterChoiceChip(values: timeIntervals),
      ],
    );
  }
}
