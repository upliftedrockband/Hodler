import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/core/widgets/responsive_max_width.dart';
import 'package:hodler/features/dashboard/presentation/exchange/connected_exchanges.dart';
import 'package:hodler/features/dashboard/presentation/exchange/exchange_connection_wizard.dart';
import 'package:hodler/features/dashboard/presentation/portfolio_overview.dart';
import 'package:hodler/features/dashboard/presentation/portfolio_value.dart';
import 'package:hodler/features/dashboard/presentation/wallets/connected_wallets.dart';
import 'package:hodler/features/dashboard/presentation/wallets/wallet_connection_form.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/page_wrapper.dart';
import '../application/exchange/exchange_bloc.dart';
import '../application/exchange/exchange_event.dart';
import '../application/exchange/exchange_state.dart';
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
  bool _isWalletsEmpty = true;
  bool _isExchangesEmpty = true;

  @override
  void initState() {
    super.initState();
    context.read<PortfolioBloc>()
      ..add(const LoadPortfolioChart())
      ..add(const LoadPortfolioSummary())
      ..add(const LoadConnectedWallets());
    context.read<ExchangeBloc>().add(const LoadExchanges());
  }

  void _onPortfolioStateChanged(BuildContext context, PortfolioState state) {
    if (state is PortfolioChartLoaded) {
      setState(() {
        _portfolioChartData = state;
      });
    }
    if (state is PortfolioSummaryLoaded) {
      setState(() => _portfolioSummary = state.portfolioSummary);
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
        child: buildDashboardPage(),
      ),
    );
  }

  Widget buildDashboardPage() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final bothEmpty = _isWalletsEmpty && _isExchangesEmpty;

    final sections = <Widget>[
      _portfolioChartData != null
          ? PortfolioValue(chartData: _portfolioChartData!)
          : const PortfolioValuePlaceholder(),
      PortfolioOverview(summaryData: _portfolioSummary),
      if (bothEmpty)
        _buildUnifiedEmptyState(l10n, theme)
      else ...[
        const ConnectedWallets(),
        const ConnectedExchanges(),
      ],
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
          floatingActionButton: FloatingActionButton(
            backgroundColor: Theme.of(context).colorScheme.secondary,
            onPressed: () => _showAddOptions(context),
            child: const Icon(Icons.add_rounded),
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              context.read<PortfolioBloc>()
                ..add(const LoadPortfolioChart())
                ..add(const LoadPortfolioSummary())
                ..add(const LoadConnectedWallets());
              context.read<ExchangeBloc>().add(const LoadExchanges());
            },
            child: SingleChildScrollView(
              primary: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: sections,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnifiedEmptyState(
      AppLocalizations l10n, ThemeData theme) {
    return ResponsiveMaxWidth(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Image.asset(
              'assets/images/empty_wallet.png',
              width: 140,
              height: 140,
            ),
            Gaps.gap24,
            Text(
              l10n.connectWalletOrExchange,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            Gaps.gap8,
            Text(
              l10n.connectExchangeToSync,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.connect,
                style: theme.textTheme.titleLarge,
              ),
              Gaps.gap16,
              _buildAddOption(
                context,
                icon: Icons.wallet,
                title: l10n.wallet,
                subtitle: l10n.connectWallet,
                onTap: () {
                  Navigator.pop(ctx);
                  _onConnectWallet();
                },
              ),
              Gaps.gap12,
              _buildAddOption(
                context,
                icon: Icons.account_balance,
                title: l10n.exchange,
                subtitle: l10n.connectExchange,
                onTap: () {
                  Navigator.pop(ctx);
                  _onConnectExchange();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(UiConstants.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(UiConstants.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(UiConstants.radiusSm),
                ),
                child: Icon(
                  icon,
                  color: theme.colorScheme.onPrimaryContainer,
                  size: 24,
                ),
              ),
              Gaps.gapW12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onConnectWallet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConnectWalletForm(
          onSubmit: (address, name, emoji, color) {
            final avatarColor = FormattingService.colorToHex(color);
            context
                .read<PortfolioBloc>()
                .add(ConnectWallet(address, name, emoji, avatarColor));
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
      builder: (context) => ExchangeConnectionWizard(
        onConnect: (exchangeType, apiKey, secret) {
          context.read<ExchangeBloc>().add(ConnectExchange(
                cryptoExchangeId: exchangeType,
                apiKey: apiKey,
                secret: secret,
              ));
        },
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
