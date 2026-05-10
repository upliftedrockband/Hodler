import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_event.dart';
import 'package:hodler/features/exchange/application/exchange_state.dart';
import 'package:hodler/features/exchange/presentation/connected_exchanges.dart';
import 'package:hodler/features/exchange/presentation/exchange_connection_wizard.dart';
import 'package:hodler/features/wallets/presentation/connected_wallets.dart';
import 'package:hodler/features/wallets/presentation/wallet_connection_form.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../settings/presentation/settings.dart';
import '../../transactions/application/transaction_bloc.dart';
import '../../transactions/domain/transaction_filter.dart';
import '../../transactions/presentation/transactions.dart';
import '../application/portfolio/portfolio_bloc.dart';
import '../application/portfolio/portfolio_event.dart';
import '../application/portfolio/portfolio_state.dart';
import 'fab_menu.dart';
import 'metrics_card.dart';
import 'portfolio_header_card.dart';
import 'year_detail_page.dart';
import 'yearly_chart.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with TickerProviderStateMixin {
  PortfolioSummaryDto? _portfolioSummary;
  PortfolioChartLoaded? _portfolioChartData;
  final notificationService = getIt<NotificationService>();
  bool _isWalletsEmpty = true;
  bool _isExchangesEmpty = true;
  bool _hubConnected = false;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    context.read<PortfolioBloc>()
      ..add(const LoadPortfolioChart())
      ..add(const LoadPortfolioSummary())
      ..add(const LoadConnectedWallets());
    context.read<ExchangeBloc>().add(const LoadExchanges());
    _startPeriodicRefresh();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startPeriodicRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        context.read<PortfolioBloc>()
          ..add(const LoadPortfolioChart())
          ..add(const LoadPortfolioSummary());
      }
    });
  }

  void _onPortfolioStateChanged(BuildContext context, PortfolioState state) {
    if (state is PortfolioChartLoaded) {
      setState(() => _portfolioChartData = state);
    }
    if (state is PortfolioSummaryLoaded) {
      setState(() {
        _portfolioSummary = state.portfolioSummary;
        if (!_hubConnected && _portfolioSummary?.portfolioId != null) {
          _hubConnected = true;
          context.read<PortfolioBloc>().add(
            ConnectToPortfolioSummaryHub(
              portfolioId: _portfolioSummary!.portfolioId!,
            ),
          );
        }
      });
    } else if (state is WalletsLoaded) {
      setState(() => _isWalletsEmpty = state.wallets.isEmpty);
    } else if (state is PortfolioError) {
      notificationService.error(context, state.message);
    } else {
      notificationService.hideCurrentSnackBar(context);
      setState(() {});
    }
  }

  void _onExchangeStateChanged(BuildContext context, ExchangeState state) {
    if (state is ExchangesLoaded) {
      setState(() => _isExchangesEmpty = state.exchanges.isEmpty);
    } else if (state is ExchangeError) {
      notificationService.error(context, state.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PortfolioBloc, PortfolioState>(
      listener: _onPortfolioStateChanged,
      child: BlocListener<ExchangeBloc, ExchangeState>(
        listener: _onExchangeStateChanged,
        child: _buildPage(),
      ),
    );
  }

  Widget _buildPage() {
    final l10n = AppLocalizations.of(context)!;
    final bothEmpty = _isWalletsEmpty && _isExchangesEmpty;

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Hodler'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<PortfolioBloc>()
            ..add(const LoadPortfolioChart())
            ..add(const LoadPortfolioSummary())
            ..add(const LoadConnectedWallets());
          context.read<ExchangeBloc>().add(const LoadExchanges());
        },
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_portfolioChartData != null)
                  PortfolioHeaderCard(data: _portfolioChartData!)
                else
                  Column(
                    children: [
                      const SizedBox(height: 8),
                      ShimmerLoading(height: 200, borderRadius: 16),
                    ],
                  ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 600;
                    final metricsWidget = _portfolioSummary != null
                        ? PortfolioMetricsCard(summary: _portfolioSummary!)
                        : Column(
                            children: [
                              const SizedBox(height: 8),
                              ShimmerLoading(height: 180, borderRadius: 16),
                            ],
                          );
                    final chartWidget = YearlyPerformanceChart(
                      spots: _portfolioChartData?.spots ?? [],
                      onYearTap: _showYearDetail,
                    );
                    final buttonWidget = _buildGlassButton(
                      label: l10n.transactions,
                      icon: Icons.receipt_long,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const TransactionsPage()),
                      ),
                    );

                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: metricsWidget),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              children: [
                                chartWidget,
                                const SizedBox(height: 20),
                                buttonWidget,
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        metricsWidget,
                        const SizedBox(height: 20),
                        chartWidget,
                        const SizedBox(height: 20),
                        buttonWidget,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                if (bothEmpty)
                  _buildEmptyState(l10n)
                else ...[
                  const ConnectedWallets(),
                  const SizedBox(height: 16),
                  const ConnectedExchanges(),
                ],
                const SizedBox(height: 100),
              ],
            ),
          ),
          ),
        ),
      ),
      floatingActionButton: DashboardFab(
        onWalletTap: _onConnectWallet,
        onExchangeTap: _onConnectExchange,
      ),
    );
  }

  void _showYearDetail(int year) {
    final filter = TransactionFilter(
      startDate: DateTime(year, 1, 1),
      endDate: DateTime(year, 12, 31, 23, 59, 59),
    );
    context.read<TransactionBloc>().add(FilterTransactions(filter));
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => YearDetailPage(
          year: year,
          spots: _portfolioChartData?.spots ?? [],
        ),
      ),
    ).then((_) {
      context.read<TransactionBloc>().add(FilterTransactions(TransactionFilter.empty));
    });
  }

  Widget _buildGlassButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppThemes.primary.withValues(alpha: 0.2),
              AppThemes.primary.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: AppThemes.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppThemes.primary, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                  color: AppThemes.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Image.asset('assets/images/empty_wallet.png',
                width: 100, height: 100),
            const SizedBox(height: 16),
            Text(l10n.connectWalletOrExchange,
                style: context.theme.textTheme.titleMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(l10n.connectExchangeToSync,
                style: context.theme.textTheme.bodyMedium,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  void _onConnectWallet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ConnectWalletForm(
          onSubmit: (address, name, emoji, color) {
            final avatarColor = FormattingService.colorToHex(color);
            context
                .read<PortfolioBloc>()
                .add(ConnectWallet(address, name, emoji, avatarColor));
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  void _onConnectExchange() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ExchangeConnectionWizard(
          onConnect: (exchangeType, apiKey, secret) {
            context.read<ExchangeBloc>().add(ConnectExchange(
                  cryptoExchangeId: exchangeType,
                  apiKey: apiKey,
                  secret: secret,
                ));
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}
