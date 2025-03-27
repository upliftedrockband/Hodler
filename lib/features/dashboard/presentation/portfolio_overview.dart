// ignore_for_file: unused_import

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/dashboard/presentation/metric_card.dart';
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

class PortfolioOverview extends StatefulWidget {
  const PortfolioOverview({super.key});

  @override
  State<PortfolioOverview> createState() => _PortfolioValueViewState();
}

class _PortfolioValueViewState extends State<PortfolioOverview> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return getIt<PortfolioBloc>()..add(LoadPortfolioSummary());
      },
      child: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: _buildPortfolioBloc,
      ),
    );
  }

  Widget _buildPortfolioBloc(context, state) {
    if (state is PortfolioLoading) {
      return LoadingIndicator();
    } else if (state is PortfolioSummaryLoaded) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildPortfolioOverviewSection(context, state),
          ],
        ),
      );
    } else if (state is PortfolioError) {
      return Center(child: Text('Error: ${state.message}'));
    } else {
      return Center(child: Text('Initial State'));
    }
  }

  String? selectedTimeInterval;

  Widget _buildPortfolioOverviewSection(
    BuildContext context,
    PortfolioSummaryLoaded state,
  ) {
    var theme = Theme.of(context);
    var summary = state.portfolioSummary;

    var isRoiPercentageNegative = summary.fiatReturnOnInvestmentPercentage < 0;
    var totalBtc = NumberFormat.currency(symbol: '₿', decimalDigits: 5)
        .format(summary.totalBitcoin);

    var totalPL = summary.fiatReturnOnInvestment.toString();
    var taxFreeFiat = summary.taxFreeFiatReturnOnInvestment.toString();
    var netInvestment = summary.fiatNetInvested.toString();
    var currentBtcPrice = summary.currentBitcoinPrice.toString();
    var avgBtcPrice = summary.averageBitcoinPrice.toString();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SectionHeader(
              title: 'Portfolio Overview',
              icon: Icons.bar_chart,
            ),
            const SizedBox(height: 16),
            GridView(
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
              ),
              shrinkWrap: true,
              scrollDirection: Axis.vertical,
              children: [
                MetricCard(
                  title: 'Total Bitcoin',
                  value: totalBtc,
                  icon: Icons.currency_bitcoin,
                  color: Colors.orange,
                ),
                MetricCard(
                  title: 'Total P/L',
                  value: totalPL,
                  icon: isRoiPercentageNegative
                      ? Icons.trending_down_rounded
                      : Icons.trending_up_rounded,
                  color: isRoiPercentageNegative
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
                MetricCard(
                  title: 'Avg BTC Price',
                  value: avgBtcPrice,
                  icon: Icons.monetization_on,
                  color: Colors.teal,
                ),
                MetricCard(
                  title: 'Net Investment',
                  value: netInvestment,
                  icon: Icons.account_balance_wallet_rounded,
                  color: Colors.green,
                ),
                MetricCard(
                  title: 'Current BTC Price',
                  value: currentBtcPrice,
                  icon: Icons.currency_bitcoin_rounded,
                  color: Colors.purple,
                ),
                MetricCard(
                  title: 'Tax-Free Fiat',
                  value: taxFreeFiat,
                  icon: Icons.attach_money_rounded,
                  color: Colors.blue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
