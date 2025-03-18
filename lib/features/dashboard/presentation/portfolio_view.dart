// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/extensions/widget_extensions.dart';
import 'package:identity_demo/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_value_card.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_value_chart.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/content_wrapper.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/section_header.dart';
import '../application/portfolio_bloc.dart';
import '../application/portfolio_event.dart';
import '../application/portfolio_state.dart';
import 'package:intl/intl.dart';

class PortfolioView extends StatelessWidget {
  const PortfolioView({super.key});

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
    const separator = SizedBox(height: 24);

    if (state is PortfolioLoading) {
      return LoadingIndicator();
    } else if (state is PortfolioSummaryLoaded) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildPortfolioValueSection(context, state),
            separator,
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

  Widget _buildPortfolioValueSection(
    BuildContext context,
    PortfolioSummaryLoaded state,
  ) {
    var summary = state.portfolioSummary;
    const separator = SizedBox(height: 16);
    var theme = Theme.of(context);

    return ContentWrapper(
      backgroundColor: theme.colorScheme.surfaceTint,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PortfolioValueCard(portfolioSummary: summary),
          separator,
          PortfolioValueChart(),
        ],
      ),
    );
  }

  // Portfolio Overview Section
  Widget _buildPortfolioOverviewSection(
      BuildContext context, PortfolioSummaryLoaded state) {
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
                _buildMetricCard(context, 'Total Bitcoin', '2.45 ₿',
                    Icons.trending_up_rounded, Colors.green),
                _buildMetricCard(context, 'Total P/L', '-\$12,450',
                    Icons.trending_down_rounded, Colors.red),
                _buildMetricCard(context, 'Tax-Free Fiat', '\$45,230',
                    Icons.attach_money_rounded, Colors.blue),
                _buildMetricCard(context, 'Net Investment', '\$82,670',
                    Icons.account_balance_wallet_rounded, Colors.orange),
                _buildMetricCard(context, 'Current BTC Price', '\$43,250',
                    Icons.currency_bitcoin_rounded, Colors.purple),
                _buildMetricCard(context, 'Avg BTC Price', '\$38,920',
                    Icons.timeline_rounded, Colors.teal),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Metric Card Widget
  Widget _buildMetricCard(BuildContext context, String title, String value,
      IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontFamily: 'Inter',
                        letterSpacing: 0.0,
                      ),
                ),
                const SizedBox(width: 4),
                Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontFamily: 'Inter Tight',
                    letterSpacing: 0.0,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
