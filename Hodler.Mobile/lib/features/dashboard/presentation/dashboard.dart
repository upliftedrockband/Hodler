import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/privacy_cubit.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/app_routes.dart';
import 'package:hodler/core/utils/landing_entry.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/core/widgets/promo_card.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_sync_status.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/yearly_performance_dto.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_event.dart';
import 'package:hodler/features/exchange/application/exchange_state.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';
import 'package:hodler/features/exchange/presentation/all_exchanges_page.dart';
import 'package:hodler/features/exchange/presentation/connected_exchanges.dart';
import 'package:hodler/features/exchange/presentation/exchange_connection_wizard.dart';
import 'package:hodler/features/insights/presentation/insights_page.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_promo_card.dart';
import 'package:hodler/features/wallets/presentation/all_wallets_page.dart';
import 'package:hodler/features/wallets/presentation/connected_wallets.dart';
import 'package:hodler/features/wallets/presentation/wallet_connection_form.dart';
import 'package:hodler/features/wallets/domain/wallet_sync_message.dart';
import 'package:hodler/features/wallets/presentation/wallet_edit_sheet.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../settings/presentation/settings.dart';
import '../../transactions/application/transaction_bloc.dart';
import '../../transactions/presentation/transactions.dart';
import '../application/portfolio/portfolio_bloc.dart';
import '../application/portfolio/portfolio_event.dart';
import '../application/portfolio/portfolio_state.dart';
import 'dashboard_brand.dart';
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

  /// Whether the chart request has finished, successfully or not. Metrics
  /// wait for the chart, but must not shimmer forever when it fails.
  bool _chartSettled = false;
  final notificationService = getIt<NotificationService>();

  /// Cached connected sources. The connected-sources layout renders only the
  /// sections that actually have rows, so an empty wallet or exchange section
  /// never leaves an empty column behind.
  List<BitcoinWalletDto>? _wallets;
  List<ExchangeDto>? _exchanges;

  /// Rows per source kind the dashboard shows before deferring to "See all".
  static const int _maxVisibleSources = 3;

  /// True only after a wallet list actually arrived from the cache or the API.
  /// A failed load leaves it false so the transactions page cannot mistake
  /// every wallet row for an orphan and unlock deletion.
  bool _walletsResolved = false;
  bool _hubConnected = false;
  final Set<String> _notifiedFailedWalletIds = {};

  bool get _sourcesResolved => _wallets != null && _exchanges != null;

  bool get _sourcesEmpty => _wallets!.isEmpty && _exchanges!.isEmpty;

  @override
  void initState() {
    super.initState();
    // Restore the cached snapshot first so a returning user sees their last
    // portfolio immediately, then refresh it from the API in the background.
    context.read<PortfolioBloc>()
      ..add(const RestoreCachedPortfolio())
      ..add(const LoadPortfolioChart())
      ..add(const LoadPortfolioSummary())
      ..add(const LoadConnectedWallets());
    context.read<ExchangeBloc>()
      ..add(const RestoreCachedExchanges())
      ..add(const LoadExchanges());
  }

  @override
  Widget build(BuildContext context) {
    // The privacy flag is app-wide, so the whole page re-renders when it flips
    // from here or from any other screen's app bar toggle.
    return PrivacyBuilder(
      builder: (context, valuesHidden) =>
          BlocListener<PortfolioBloc, PortfolioState>(
            listener: _onPortfolioStateChanged,
            child: BlocListener<ExchangeBloc, ExchangeState>(
              listener: _onExchangeStateChanged,
              child: _buildPage(valuesHidden),
            ),
          ),
    );
  }

  /// The web build's landing page is the product's front door. The app bar
  /// brand opens its own `/home` route and restores the app entry on the way
  /// back, so the dashboard is never more than one tap away.
  void _openLanding() {
    markLandingEntryInUrl();
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.landing).whenComplete(markAppEntryInUrl);
  }

  Widget _buildPage(bool valuesHidden) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      // The bar is frosted glass, so the dashboard has to pass behind it.
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        flexibleSpace: glassAppBarSurface(context),
        // The brand's own padding is bought back here so the mark keeps the
        // same optical left edge on web, where the lockup is tappable.
        titleSpacing: kIsWeb ? 12 : null,
        title: DashboardBrand(onOpenLanding: kIsWeb ? _openLanding : null),
        actions: [
          const PrivacyToggleButton(),
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        // The dashboard starts behind the glass bar, so the spinner has to
        // start below it instead of surfacing under the glass.
        edgeOffset: glassAppBarInset(context).top,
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
              // Start below the bar, then let the cards slide under it.
              padding: glassAppBarInset(
                context,
              ).add(const EdgeInsets.symmetric(horizontal: 16, vertical: 16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The header, metrics and chart form one visual block. Hold
                  // metrics until the chart snapshot is in, otherwise they pop
                  // in on their own while the chart and yearly performance are
                  // still loading.
                  if (_portfolioChartData != null)
                    PortfolioHeaderCard(
                      data: _portfolioChartData!,
                      valuesHidden: valuesHidden,
                    )
                  else
                    ShimmerLoading(height: 200, borderRadius: 16),
                  Gaps.gap16,
                  _portfolioSummary != null &&
                          (_portfolioChartData != null || _chartSettled)
                      ? PortfolioMetricsCard(
                          summary: _portfolioSummary!,
                          valuesHidden: valuesHidden,
                        )
                      : ShimmerLoading(height: 180, borderRadius: 16),
                  Gaps.gap16,
                  _portfolioChartData != null
                      ? _buildChartAndTransactions(valuesHidden)
                      : const ShimmerLoading(height: 350, borderRadius: 16),
                  Gaps.gap16,
                  if (!_sourcesResolved)
                    const ShimmerLoading(height: 150, borderRadius: 16)
                  else if (_sourcesEmpty)
                    _buildEmptyState(l10n)
                  else
                    _buildConnectedSources(valuesHidden),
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

  Widget _buildChartAndTransactions(bool valuesHidden) {
    final spots = _portfolioChartData?.spots ?? [];

    final yearlyChart = YearlyPerformanceChart(
      years: _portfolioChartData?.yearlyPerformance ?? const [],
      onYearTap: _showYearDetail,
      valuesHidden: valuesHidden,
    );

    final transactionCard = TransactionsPromoCard(onTap: _openTransactions);
    // Both entries keep the compact plated tile at every width, so the two
    // cards match in size whether they share the chart's column or stack under
    // it. The full-width stack keeps the tinted accent surface.
    final insightsTile = InsightsPromoCard(
      onTap: _openInsights,
      layout: PromoCardLayout.plated,
    );
    final insightsStacked = InsightsPromoCard(
      onTap: _openInsights,
      layout: PromoCardLayout.plated,
      tone: PromoCardTone.tinted,
    );

    final isInitial = spots.every((spot) => spot.portfolioValue.amount <= 0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        // The two entries stack in the column beside the chart once the row can
        // hold both: the ledger on top, Learn & Insights directly under it. The
        // chart sets the row's height and the tiles split what is left of the
        // column, each pinning its action to its base, so the pair closes on one
        // line instead of leaving a hole under the shorter card. The chart
        // reports a few pixels less than it lays out (see
        // [_IntrinsicHeightSlack]), so it gets that room back here.
        if (!isInitial && width >= MediaQueryService.breakpointMedium) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 2,
                  child: _IntrinsicHeightSlack(slack: 8, child: yearlyChart),
                ),
                Gaps.gapW16,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: transactionCard),
                      Gaps.gap16,
                      Expanded(child: insightsTile),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // Below the medium breakpoint the chart cannot share a row, so the
        // entries stack under it in the order they rank. The empty portfolio
        // has no chart to sit above at all.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isInitial) yearlyChart,
            if (!isInitial) const SizedBox(height: 16),
            transactionCard,
            Gaps.gap16,
            insightsStacked,
          ],
        );
      },
    );
  }

  Widget _buildConnectedSources(bool valuesHidden) {
    const walletsKey = ValueKey('connected_wallets');
    const exchangesKey = ValueKey('connected_exchanges');

    final wallets = _wallets ?? const [];
    final exchanges = _exchanges ?? const [];

    final sections = <Widget>[
      if (wallets.isNotEmpty)
        ConnectedWallets(
          key: walletsKey,
          wallets: wallets,
          currentBitcoinPrice: _portfolioSummary?.currentBitcoinPrice,
          onDisconnect: _disconnectWallet,
          onEdit: _editWallet,
          valuesHidden: valuesHidden,
          maxVisible: _maxVisibleSources,
          onSeeAll: _openAllWallets,
          horizontalPadding: 0,
        ),
      if (exchanges.isNotEmpty)
        ConnectedExchanges(
          key: exchangesKey,
          exchanges: exchanges,
          onDisconnect: _disconnectExchange,
          maxVisible: _maxVisibleSources,
          onSeeAll: _openAllExchanges,
          horizontalPadding: 0,
        ),
    ];

    // Only one source is connected: let it own the full width instead of
    // leaving an empty column behind.
    if (sections.length == 1) return sections.single;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < MediaQueryService.breakpointCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < sections.length; i++) ...[
                if (i > 0) Gaps.gap16,
                sections[i],
              ],
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: sections[0]),
            Gaps.gapW16,
            Expanded(child: sections[1]),
          ],
        );
      },
    );
  }

  void _disconnectWallet(BitcoinWalletDto wallet) {
    setState(() {
      _wallets = [...?_wallets]
        ..removeWhere((candidate) => candidate.id == wallet.id);
    });
    context.read<PortfolioBloc>().add(DisconnectWallet(wallet.id));
  }

  void _editWallet(BitcoinWalletDto wallet) {
    WalletEditSheet.show(context, wallet);
  }

  void _disconnectExchange(ExchangeDto exchange, bool removeTransactions) {
    setState(() {
      _exchanges = [...?_exchanges]
        ..removeWhere((candidate) => candidate.id == exchange.id);
    });
    context.read<ExchangeBloc>().add(
      DisconnectExchange(exchange.cryptoExchangeId, removeTransactions),
    );
  }

  void _onPortfolioStateChanged(BuildContext context, PortfolioState state) {
    if (state is PortfolioChartLoaded) {
      setState(() {
        _portfolioChartData = state;
        _chartSettled = true;
      });
    }
    if (state is PortfolioSummaryLoaded) {
      setState(() {
        _portfolioSummary = state.portfolioSummary;
        if (_portfolioChartData != null) {
          _portfolioChartData = PortfolioChartLoaded(
            spots: _portfolioChartData!.spots,
            portfolioValueInFiat: state.portfolioSummary.portfolioValue,
            fiatReturnOnInvestmentPercentage:
                state.portfolioSummary.fiatReturnOnInvestmentPercentage,
            yearlyPerformance: _portfolioChartData!.yearlyPerformance,
          );
        }
        if (!_hubConnected &&
            !state.fromCache &&
            _portfolioSummary?.portfolioId != null) {
          _hubConnected = true;
          context.read<PortfolioBloc>().add(
            ConnectToPortfolioSummaryHub(
              portfolioId: _portfolioSummary!.portfolioId!,
            ),
          );
        }
      });
    } else if (state is WalletsLoaded) {
      final previousStatuses = {
        for (final wallet in _wallets ?? const <BitcoinWalletDto>[])
          wallet.id: wallet.syncStatus,
      };
      setState(() {
        _wallets = state.wallets;
        _walletsResolved = true;
      });
      final l10n = AppLocalizations.of(context)!;
      for (final wallet in state.wallets) {
        if (wallet.syncStatus != BitcoinWalletSyncStatus.failed) {
          _notifiedFailedWalletIds.remove(wallet.id);
          continue;
        }
        final previous = previousStatuses[wallet.id];
        if (previous != null &&
            previous != BitcoinWalletSyncStatus.failed &&
            _notifiedFailedWalletIds.add(wallet.id)) {
          notificationService.error(
            context,
            walletSyncFailureMessage(l10n, wallet.syncFailureCode),
          );
        }
      }
    } else if (state is WalletsError) {
      setState(() {
        _wallets ??= const [];
        _walletsResolved = false;
      });
      notificationService.error(context, state.message);
    } else if (state is PortfolioError) {
      setState(() => _chartSettled = true);
      notificationService.error(context, state.message);
    } else {
      notificationService.hideCurrentSnackBar(context);
      setState(() {});
    }
  }

  void _onExchangeStateChanged(BuildContext context, ExchangeState state) {
    if (state is ExchangesLoaded) {
      setState(() => _exchanges = state.exchanges);
    } else if (state is ExchangeConnected) {
      notificationService.success(
        context,
        AppLocalizations.of(context)!.exchangeConnectedSuccess,
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (state is ExchangeError) {
      setState(() => _exchanges ??= const []);
      notificationService.error(context, state.message);
    }
  }

  void _openTransactions() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionsPage(
          connectedWalletIds: _walletsResolved
              ? _wallets!.map((wallet) => wallet.id).toSet()
              : null,
        ),
      ),
    );
  }

  void _openInsights() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InsightsPage(summary: _portfolioSummary),
      ),
    );
  }

  void _openAllWallets() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AllWalletsPage(wallets: _wallets ?? const []),
      ),
    );
  }

  void _openAllExchanges() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AllExchangesPage(exchanges: _exchanges ?? const []),
      ),
    );
  }

  YearlyPerformanceDto? _performanceForYear(int year) {
    final years = _portfolioChartData?.yearlyPerformance ?? const [];
    for (final performance in years) {
      if (performance.year == year) return performance;
    }
    return null;
  }

  void _showYearDetail(int year) {
    context.read<TransactionBloc>().add(LoadTransactions());
    final performance = _performanceForYear(year);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => YearDetailPage(
          year: year,
          spots: _portfolioChartData?.spots ?? [],
          performance: performance,
        ),
      ),
    ).then((_) {
      if (!mounted) return;
      context.read<TransactionBloc>().add(LoadYearTransactions(year));
    });
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Image.asset(
              'assets/images/empty_wallet.png',
              width: 100,
              height: 100,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.connectWalletOrExchange,
              style: context.theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.connectExchangeToSync,
              style: context.theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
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
          onConnect: (exchangeType, apiKey, secret, passphrase) {
            context.read<ExchangeBloc>().add(
              ConnectExchange(
                cryptoExchangeId: exchangeType,
                apiKey: apiKey,
                secret: secret,
                passphrase: passphrase,
              ),
            );
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}

/// Adds a safety margin to the height a child reports to [IntrinsicHeight].
///
/// [IntrinsicHeight] rounds each line of text down when it asks a card for its
/// intrinsic height, while the real layout rounds up; the Arabic and Farsi
/// fallback fonts widen that gap. A row that stretches a sibling to this card's
/// intrinsic height would then clip the card's last line by a pixel or two.
/// The wrapper reserves that room without changing the card's content, so the
/// chart's year labels always have their full line height.
class _IntrinsicHeightSlack extends SingleChildRenderObjectWidget {
  final double slack;

  const _IntrinsicHeightSlack({
    required this.slack,
    required Widget super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderIntrinsicHeightSlack(slack);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderIntrinsicHeightSlack renderObject,
  ) {
    renderObject.slack = slack;
  }
}

class _RenderIntrinsicHeightSlack extends RenderProxyBox {
  _RenderIntrinsicHeightSlack(this._slack);

  double _slack;

  set slack(double value) {
    if (_slack == value) return;
    _slack = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width) + _slack;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width) + _slack;
}
