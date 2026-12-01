import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/privacy_cubit.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/core/widgets/responsive_page.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/insights/data/insights_service.dart';
import 'package:hodler/features/insights/domain/market_context.dart';
import 'package:hodler/features/insights/presentation/widgets/concepts_card.dart';
import 'package:hodler/features/insights/presentation/widgets/halving_card.dart';
import 'package:hodler/features/insights/presentation/widgets/holdings_scenario_card.dart';
import 'package:hodler/features/insights/presentation/widgets/market_context_card.dart';
import 'package:hodler/features/insights/presentation/widgets/sats_converter_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The learning surface behind the dashboard's insights card.
///
/// Everything here is either a fact about Bitcoin itself (the halving schedule,
/// what a sat is) or a figure read from the instance (stored daily closes, the
/// portfolio summary). It deliberately has no news feed and no forecast: Hodler
/// does not fetch a third-party sentiment score and does not predict prices, so
/// the page explains the number on the dashboard instead of dressing up a
/// guess as data.
///
/// The page lives behind the dashboard, so it reads the portfolio summary the
/// dashboard already loaded and listens for live price ticks instead of
/// issuing a second summary request.
class InsightsPage extends StatefulWidget {
  /// The summary the dashboard holds when the page opens. Optional because the
  /// page can also be opened before the summary arrives; the bloc listener
  /// fills it in.
  final PortfolioSummaryDto? summary;

  const InsightsPage({super.key, this.summary});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  final InsightsService _service = getIt<InsightsService>();

  PortfolioSummaryDto? _summary;
  MarketContext? _market;
  List<HalvingPrices>? _halvingPrices;
  bool _loadingHistory = false;
  Future<void>? _historyLoad;

  @override
  void initState() {
    super.initState();
    _summary = widget.summary;
    _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;

    return BlocListener<PortfolioBloc, PortfolioState>(
      listenWhen: (previous, current) => current is PortfolioSummaryLoaded,
      listener: (context, state) {
        if (state is! PortfolioSummaryLoaded) return;
        setState(() => _summary = state.portfolioSummary);
        // The first summary may arrive after the page opened; the history can
        // only be fetched once the currency and live price are known.
        _loadHistory();
      },
      child: PrivacyBuilder(
        builder: (context, valuesHidden) => Scaffold(
          appBar: HodlerAppBar(
            title: l10n.insights,
            actions: const [PrivacyToggleButton()],
          ),
          body: RefreshIndicator(
            onRefresh: _reload,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ResponsivePageBody(
                maxWidth: 1120,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.insightsHeadline,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontSize: 26,
                                letterSpacing: -0.5,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: context.spacing.sm),
                            Text(
                              l10n.insightsIntro,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 14,
                                height: 1.55,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: context.spacing.xl),
                      MarketContextCard(
                        currentPrice: _summary?.currentBitcoinPrice.amount,
                        currency: _currency,
                        market: _market,
                        loading: _loadingHistory,
                      ),
                      SizedBox(height: context.spacing.lg),
                      _CardPair(
                        children: [
                          if (_summary == null)
                            const ShimmerLoading(height: 320)
                          else
                            HoldingsScenarioCard(
                              summary: _summary!,
                              valuesHidden: valuesHidden,
                            ),
                          SatsConverterCard(
                            currentPrice: _summary?.currentBitcoinPrice.amount,
                            currency: _currency,
                          ),
                        ],
                      ),
                      SizedBox(height: context.spacing.lg),
                      _CardPair(
                        children: [
                          HalvingCard(
                            currency: _currency,
                            prices: _halvingPrices,
                          ),
                          const ConceptsCard(),
                        ],
                      ),
                      SizedBox(height: context.spacing.xl),
                      Text(
                        l10n.insightsDisclaimer,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          height: 1.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  FiatCurrency get _currency =>
      _summary?.currentBitcoinPrice.fiatCurrency ?? FiatCurrency.none;

  /// Re-reads the stored closes, e.g. when the user pulls to refresh. A price
  /// tick alone does not: the closes it compares against have not changed.
  Future<void> _reload() async {
    setState(() {
      _market = null;
      _halvingPrices = null;
      _historyLoad = null;
    });
    await _loadHistory();
  }

  /// Fetches the closes behind the market band and the halving card.
  ///
  /// Both requests start together and each fills only its own card, so a gap in
  /// the instance's price history blanks one cell instead of emptying the page.
  /// Repeated calls while a load is in flight reuse it, so live summary ticks
  /// never stack requests.
  Future<void> _loadHistory() {
    final summary = _summary;
    if (summary == null) return Future.value();
    final inFlight = _historyLoad;
    if (inFlight != null) return inFlight;

    setState(() => _loadingHistory = true);
    final load = _fetchHistory(summary).whenComplete(() {
      if (mounted) setState(() => _loadingHistory = false);
    });
    return _historyLoad = load;
  }

  Future<void> _fetchHistory(PortfolioSummaryDto summary) async {
    final currency = summary.currentBitcoinPrice.fiatCurrency;
    final price = summary.currentBitcoinPrice.amount;

    final marketFuture = _service
        .marketContext(currentPrice: price, currency: currency)
        .catchError((Object _) => const MarketContext());
    final halvingFuture = _service
        .halvingHistory(currency: currency)
        .catchError((Object _) => <HalvingPrices>[]);

    final market = await marketFuture;
    if (!mounted) return;
    setState(() => _market = market);

    final halving = await halvingFuture;
    if (!mounted) return;
    setState(() => _halvingPrices = halving);
  }
}

/// Two cards side by side once the page is wide enough, stacked below that.
///
/// Unlike a stretched grid, each card keeps its own height: these sections are
/// read rather than compared, so a shorter card simply ends earlier.
class _CardPair extends StatelessWidget {
  final List<Widget> children;

  /// Width at which the pair sits side by side.
  static const double minWidth = 880;

  const _CardPair({required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < minWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: context.spacing.lg),
                children[i],
              ],
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(width: context.spacing.lg),
              Expanded(child: children[i]),
            ],
          ],
        );
      },
    );
  }
}
