import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import '../../transactions/presentation/transactions.dart';
import '../application/portfolio/portfolio_bloc.dart';
import '../application/portfolio/portfolio_event.dart';
import '../application/portfolio/portfolio_state.dart';
import 'fab_menu.dart';
import 'metrics_card.dart';
import 'portfolio_header_card.dart';
import 'transactions_promo_card.dart';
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
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_portfolioChartData != null)
                    PortfolioHeaderCard(data: _portfolioChartData!)
                  else
                    ShimmerLoading(height: 200, borderRadius: 16),
                  const SizedBox(height: 20),
                  _buildPageHeader(context),
                  const SizedBox(height: 24),
                  _portfolioSummary != null
                      ? PortfolioMetricsCard(summary: _portfolioSummary!)
                      : ShimmerLoading(height: 180, borderRadius: 16),
                  const SizedBox(height: 16),
                  _buildChartAndTransactions(),
                  const SizedBox(height: 20),
                  if (bothEmpty)
                    _buildEmptyState(l10n)
                  else
                    _buildConnectedSources(),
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

  Widget _buildPageHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Overview',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.44,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Portfolio',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                    color: const Color(0xFFF1F5F9),
                  ),
            ),
          ],
        ),
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppThemes.success,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'Live',
              style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChartAndTransactions() {
    final spots = _portfolioChartData?.spots ?? [];
    final chart = YearlyPerformanceChart(spots: spots, onYearTap: _showYearDetail);
    final txCard = TransactionsPromoCard(onTap: _openTransactions);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [chart, const SizedBox(height: 16), txCard],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 2, child: chart),
              const SizedBox(width: 16),
              Expanded(child: txCard),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConnectedSources() {
    final wallets = const ConnectedWallets();
    final exchanges = const ConnectedExchanges();

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            children: [wallets, const SizedBox(height: 16), exchanges],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: wallets),
            const SizedBox(width: 16),
            Expanded(child: exchanges),
          ],
        );
      },
    );
  }

  void _openTransactions() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TransactionsPage()),
    );
  }

  void _showYearDetail(int year) {
    context.read<TransactionBloc>().add(LoadTransactions());
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => YearDetailPage(
          year: year,
          spots: _portfolioChartData?.spots ?? [],
        ),
      ),
    ).then((_) {
      context.read<TransactionBloc>().add(LoadTransactions());
    });
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Image.asset('assets/images/empty_wallet.png', width: 100, height: 100),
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
        child: const ConnectWalletForm(),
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
