import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/widgets/loading_indicator.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_overview.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_value.dart';
import 'package:identity_demo/features/dashboard/presentation/wallets/wallet_connection_form.dart';
import 'package:identity_demo/features/dashboard/presentation/wallets/wallet_details_page.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/page_wrapper.dart';
import '../../../core/widgets/section_header.dart';
import '../application/portfolio/portfolio_bloc.dart';
import '../application/portfolio/portfolio_event.dart';
import '../application/portfolio/portfolio_state.dart';
import '../domain/portfolio/bitcoin_wallet_dto.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';
import 'package:intl/intl.dart';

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
  void initState() {
    super.initState();
    context.read<PortfolioBloc>()
      ..add(LoadPortfolioChart())
      ..add(LoadPortfolioSummary())
      ..add(const LoadConnectedWallets());
  }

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
    return BlocBuilder<PortfolioBloc, PortfolioState>(
      buildWhen: (prev, curr) =>
          curr is WalletsLoading ||
          curr is WalletsLoaded ||
          curr is WalletsError,
      builder: (context, state) {
        if (state is WalletsLoading) {
          return const LoadingIndicator();
        } else if (state is WalletsError) {
          return Column(
            children: [
              const SectionHeader(
                  title: 'Connected Wallets', icon: Icons.wallet),
              const SizedBox(height: 16),
              Text(state.message, style: TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              _buildConnectWalletButton(context),
            ],
          );
        } else if (state is WalletsLoaded) {
          final wallets = state.wallets;
          if (wallets.isEmpty) {
            return Column(
              children: [
                const SectionHeader(
                    title: 'Connected Wallets', icon: Icons.wallet),
                const SizedBox(height: 16),
                Image.asset('assets/images/empty_wallet.png',
                    width: 120, height: 120),
                const SizedBox(height: 16),
                const Text('No wallets connected yet.',
                    style: TextStyle(fontSize: 18)),
                const SizedBox(height: 8),
                const Text('Connect your first wallet to get started!'),
                const SizedBox(height: 16),
                _buildConnectWalletButton(context),
              ],
            );
          }
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SectionHeader(
                      title: 'Connected Wallets', icon: Icons.wallet),
                  _buildConnectWalletButton(context),
                ],
              ),
              const SizedBox(height: 16),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: wallets.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final wallet = wallets[i];
                  return GestureDetector(
                    onTap: _onConnectedWalletTap(context, wallet),
                    child: Dismissible(
                      key: Key(wallet.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        color: Colors.red,
                        child: const Padding(
                          padding: EdgeInsets.only(right: 20),
                          child: Icon(Icons.delete, color: Colors.white),
                        ),
                      ),
                      confirmDismiss: (_) async {
                        return await showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Disconnect Wallet'),
                            content: const Text(
                                'Are you sure you want to disconnect this wallet?'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel')),
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Disconnect',
                                      style: TextStyle(color: Colors.red))),
                            ],
                          ),
                        );
                      },
                      onDismissed: (_) {
                        context
                            .read<PortfolioBloc>()
                            .add(DisconnectWallet(wallet.id));
                      },
                      child: _buildWalletCard(
                        context,
                        wallet.walletName,
                        wallet.address,
                        '₿ ${wallet.balance.toStringAsFixed(4)}',
                        '\$1000,23',
                        // Optionally format fiat value if available
                        wallet.transactions.isNotEmpty
                            ? DateFormat.yMMMd()
                                .add_Hm()
                                .format(wallet.transactions.last.timestamp)
                            : 'No transactions',
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        }
        // Default fallback
        return const SizedBox.shrink();
      },
    );
  }

  // Handle wallet tap
  VoidCallback _onConnectedWalletTap(
    BuildContext context,
    BitcoinWalletDto wallet,
  ) {
    return () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WalletDetailsPage(wallet: wallet),
        ),
      );
    };
  }

  Widget _buildConnectWalletButton(BuildContext context) {
    return IconButton(
      onPressed: _onConnectWallet,
      icon: Icon(Icons.add_rounded),
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.secondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }

  void _onConnectWallet() async {
    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (context) => WalletConnectionForm(
          onSubmit: (address, name, emoji, color) {
            final avatarColor =
                '#${color.toARGB32().toRadixString(16).substring(2)}';

            context.read<PortfolioBloc>().add(
                  ConnectWallet(
                    address,
                    name,
                    emoji,
                    avatarColor,
                  ),
                );
          },
        ),
      );

      // todo: reown appkit integration
    } catch (e) {
      debugPrint('Wallet connection error: $e');
      notificationService.error(context, 'Wallet connection failed: $e');
    }
  }

  // Wallet Card Widget
  Widget _buildWalletCard(BuildContext context, String name, String address,
      String btcAmount, String usdAmount, String lastTransaction) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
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
