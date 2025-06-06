import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/extensions/widget_extensions.dart';
import 'package:identity_demo/core/widgets/loading_indicator.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_bloc.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_event.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_state.dart';
import 'package:identity_demo/features/dashboard/presentation/exchange/exchange_item.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_overview.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_value.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/page_wrapper.dart';
import '../../../core/widgets/section_header.dart';
import '../application/portfolio/portfolio_bloc.dart';
import '../application/portfolio/portfolio_event.dart';
import '../application/portfolio/portfolio_state.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  PortfolioSummaryDto? _portfolioSummary;
  PortfolioChartLoaded? _portfolioChartData;

  final notificationService = getIt<NotificationService>();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  String? selectedTimeInterval;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PortfolioBloc, PortfolioState>(
      listener: (BuildContext context, PortfolioState state) {
        if (state is PortfolioChartLoaded) {
          setState(() {
            _portfolioChartData = state;
          });
        }
        if (state is PortfolioSummaryLoaded) {
          setState(() => _portfolioSummary = state.portfolioSummary);
        } else if (state is PortfolioError) {
          notificationService.error(context, state.message);
        } else {
          notificationService.hideCurrentSnackBar(context);
          setState(() {});
        }
      },
      child: buildDashboardPage(context, context.read<PortfolioBloc>().state),
    );
  }

  PageWrapper buildDashboardPage(
    BuildContext context,
    PortfolioState state,
  ) {
    final sections = [
      _portfolioChartData != null
          ? PortfolioValue(chartData: _portfolioChartData!)
          : const PortfolioValuePlaceholder(),
      _portfolioSummary != null
          ? PortfolioOverview(summaryData: _portfolioSummary!)
          : const PortfolioOverviewPlaceholder(),
      _buildConnectedWalletsSection(context),
    ];

    return PageWrapper(
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: Theme.of(context).colorScheme.surfaceTint,
          body: RefreshIndicator(
            onRefresh: () async {
              context.read<PortfolioBloc>()
                ..add(LoadPortfolioChart())
                ..add(LoadPortfolioSummary());
            },
            child: SingleChildScrollView(
              primary: false,
              child: Column(mainAxisSize: MainAxisSize.min, children: sections),
            ),
          ),
        ),
      ),
    );
  }

// Connected Wallets Section
  Widget _buildConnectedWalletsSection(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SectionHeader(
                  title: 'Connected Wallets',
                  icon: Icons.wallet,
                ),
                IconButton(
                  onPressed: _onConnectWallet,
                  icon: Icon(Icons.add_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildWalletCard(context, 'Primary Wallet', 'bc1q....3vx8k9',
                    '₿ 0.2845', '\$11,234.50', '2 hours ago'),
                _buildWalletCard(context, 'Savings Wallet', 'bc1q....7m2n4',
                    '₿ 1.5000', '\$59,025.00', '5 days ago'),
                _buildWalletCard(context, 'Trading Wallet', 'bc1q....9p6k2',
                    '₿ 0.7523', '\$29,645.85', '1 day ago'),
              ].divide(const SizedBox(height: 12)),
            ),
          ],
        ),
      ),
    );
  }

  void _onConnectWallet() {
    print('Add Wallet Pressed');
  }

  // Wallet Card Widget
  Widget _buildWalletCard(BuildContext context, String name, String address,
      String btcAmount, String usdAmount, String lastTransaction) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.tertiary,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.0,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    address,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSecondary,
                          letterSpacing: 0.0,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Last transaction:',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontFamily: 'Inter',
                              letterSpacing: 0.0,
                            ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        lastTransaction,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context).colorScheme.secondary,
                              letterSpacing: 0.0,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  btcAmount,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontFamily: 'Inter Tight',
                        color: Theme.of(context).colorScheme.primary,
                        letterSpacing: 0.0,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  usdAmount,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        // color: Theme.of(context).colorScheme.secondaryText,
                        letterSpacing: 0.0,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PortfolioValuePlaceholder extends StatelessWidget {
  const PortfolioValuePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoadingIndicator();
  }
}

class PortfolioOverviewPlaceholder extends StatelessWidget {
  const PortfolioOverviewPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoadingIndicator();
  }
}
