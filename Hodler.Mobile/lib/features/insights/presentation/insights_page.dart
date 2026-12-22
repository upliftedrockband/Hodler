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
import 'package:hodler/features/insights/domain/bitcoin_news.dart';
import 'package:hodler/features/insights/domain/bitcoin_price_point.dart';
import 'package:hodler/features/insights/domain/market_context.dart';
import 'package:hodler/features/insights/domain/market_sentiment.dart';
import 'package:hodler/features/insights/presentation/widgets/bitcoin_news_card.dart';
import 'package:hodler/features/insights/presentation/widgets/bitcoin_whitepaper_section.dart';
import 'package:hodler/features/insights/presentation/widgets/concepts_card.dart';
import 'package:hodler/features/insights/presentation/widgets/fear_greed_card.dart';
import 'package:hodler/features/insights/presentation/widgets/halving_card.dart';
import 'package:hodler/features/insights/presentation/widgets/holdings_scenario_card.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_market_layout.dart';
import 'package:hodler/features/insights/presentation/widgets/lightning_network_section.dart';
import 'package:hodler/features/insights/presentation/widgets/market_context_card.dart';
import 'package:hodler/features/insights/presentation/widgets/sats_converter_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The learning surface behind the dashboard's insights card.
///
/// Everything here is either a fact about Bitcoin itself (the halving schedule,
/// what a sat is), a figure read from the instance (stored daily closes, the
/// portfolio summary), the Crypto Fear &amp; Greed Index published by
/// alternative.me, or headlines from the Bitcoin feeds the instance follows.
/// Nothing here is a forecast: the page explains the market instead of
/// predicting it.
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
  List<BitcoinPricePoint>? _priceHistory;
  MarketSentiment _sentiment = const MarketSentiment.empty();
  List<BitcoinNewsArticle>? _news;
  List<HalvingPrices>? _halvingPrices;
  bool _loadingHistory = false;
  Future<void>? _historyLoad;

  /// False once the instance reports its headline and sentiment feeds are
  /// switched off; the two cards are then left out of the page.
  bool _feedsEnabled = true;
  Future<bool>? _feedsCheck;

  @override
  void initState() {
    super.initState();
    _summary = widget.summary;
    _checkFeeds();
    _loadHistory();
  }

  /// Asks whether the market feeds are on. It needs no summary, so it starts
  /// with the page; the sentiment and news reads wait for it.
  Future<bool> _checkFeeds() {
    return _feedsCheck = _service
        .marketFeedsEnabled()
        .catchError((Object _) => true)
        .then((enabled) {
          if (mounted && enabled != _feedsEnabled) {
            setState(() => _feedsEnabled = enabled);
          }
          return enabled;
        });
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
          // The glass bar blurs the page, so the page has to pass behind it.
          extendBodyBehindAppBar: true,
          appBar: HodlerAppBar(
            title: l10n.insights,
            actions: const [PrivacyToggleButton()],
          ),
          body: RefreshIndicator(
            onRefresh: _reload,
            // The page starts behind the bar now, so the spinner has to start
            // below it too instead of surfacing under the glass.
            edgeOffset: glassAppBarInset(context).top,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              // Start below the bar, then let the content slide under it.
              padding: glassAppBarInset(
                context,
              ).add(const EdgeInsets.only(top: 8)),
              child: ResponsivePageBody(
                maxWidth: 1120,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 40),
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
                      InsightsMarketLayout(
                        feedsEnabled: _feedsEnabled,
                        marketCard: MarketContextCard(
                          currentPrice: _currentPrice,
                          currency: _currency,
                          market: _market,
                          history: _priceHistory,
                          loadHistory: _loadPriceHistory,
                          loading: _loading,
                        ),
                        sentimentCard: FearGreedCard(
                          sentiment: _sentiment,
                          loading: _loading,
                        ),
                        newsCard: BitcoinNewsCard(
                          articles: _news ?? const [],
                          loading: _loading,
                        ),
                      ),
                      SizedBox(height: context.spacing.lg),
                      InsightsCardRow(
                        children: [
                          if (_summary == null)
                            const _HoldingsCardSkeleton()
                          else
                            HoldingsScenarioCard(
                              summary: _summary!,
                              valuesHidden: valuesHidden,
                            ),
                          SatsConverterCard(
                            currentPrice: _currentPrice,
                            currency: _currency,
                          ),
                        ],
                      ),
                      SizedBox(height: context.spacing.lg),
                      InsightsCardRow(
                        children: [
                          HalvingCard(
                            currency: _currency,
                            prices: _halvingPrices,
                          ),
                          const ConceptsCard(),
                        ],
                      ),
                      const SizedBox(height: 40),
                      const BitcoinWhitepaperSection(),
                      const SizedBox(height: 32),
                      const LightningNetworkSection(),
                      const SizedBox(height: 32),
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

  /// The live price, or null while it is unknown or not positive. A zero price
  /// would turn every percentage move into -100% instead of "unavailable".
  double? get _currentPrice {
    final price = _summary?.currentBitcoinPrice.amount;
    return price != null && price > 0 ? price : null;
  }

  /// True until the page has a summary to work from and its market data has
  /// been read. The cards keep their skeletons in that window; "unavailable" is
  /// only true once a read has actually finished empty.
  bool get _loading => _summary == null || _loadingHistory;

  /// The closes behind a window the price card's pills select. The service
  /// splits windows wider than one API request, so 2Y, 3Y and Max are one call
  /// from the card's point of view.
  Future<List<BitcoinPricePoint>> _loadPriceHistory(
    DateTime from,
    DateTime to,
  ) => _service.priceHistory(from: from, to: to, currency: _currency);

  /// Re-reads the stored closes, e.g. when the user pulls to refresh. A price
  /// tick alone does not: the closes it compares against have not changed.
  Future<void> _reload() async {
    setState(() {
      _market = null;
      _priceHistory = null;
      _sentiment = const MarketSentiment.empty();
      _news = null;
      _halvingPrices = null;
      _historyLoad = null;
    });
    _checkFeeds();
    await _loadHistory();
  }

  /// Fetches the closes behind the market band and the price chart, the
  /// cached sentiment reading, and the headlines.
  ///
  /// The requests start together and each fills only its own card, so a gap in
  /// the instance's price history or an unreachable feed blanks one cell instead
  /// of emptying the page. Repeated calls while a load is in flight reuse it, so
  /// live summary ticks never stack requests.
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
    final price = _currentPrice;
    final today = DateTime.now();

    final marketFuture = _service
        .marketContext(currentPrice: price, currency: currency, today: today)
        .catchError((Object _) => const MarketContext());
    // The chart covers the same year the one-year move compares against, so
    // the line and the figure describe one window.
    final historyFuture = _service
        .priceHistory(
          from: today.subtract(const Duration(days: 365)),
          to: today,
          currency: currency,
        )
        .catchError((Object _) => <BitcoinPricePoint>[]);
    // A disabled feed is never asked for: the cards are hidden anyway.
    final feeds = _feedsCheck ?? Future.value(true);
    final sentimentFuture = feeds
        .then(
          (enabled) => enabled
              ? _service.marketSentiment()
              : Future.value(const MarketSentiment.empty()),
        )
        .catchError((Object _) => const MarketSentiment.empty());
    final newsFuture = feeds
        .then(
          (enabled) => enabled
              ? _service.bitcoinNews()
              : Future.value(const <BitcoinNewsArticle>[]),
        )
        .catchError((Object _) => <BitcoinNewsArticle>[]);
    final halvingFuture = _service
        .halvingHistory(currency: currency)
        .catchError((Object _) => <HalvingPrices>[]);

    final market = await marketFuture;
    if (!mounted) return;
    setState(() => _market = market);

    final history = await historyFuture;
    if (!mounted) return;
    setState(() => _priceHistory = history);

    final sentiment = await sentimentFuture;
    if (!mounted) return;
    setState(() => _sentiment = sentiment);

    final news = await newsFuture;
    if (!mounted) return;
    setState(() => _news = news);

    final halving = await halvingFuture;
    if (!mounted) return;
    setState(() => _halvingPrices = halving);
  }
}

/// The holdings card before the summary arrives.
///
/// It keeps the card's own header and padding so the page does not swap a
/// card for a bare grey slab while the dashboard is still loading.
class _HoldingsCardSkeleton extends StatelessWidget {
  const _HoldingsCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return InsightsCard(
      icon: Icons.tune,
      title: l10n.insightsHoldingsAtPriceTitle,
      description: l10n.insightsHoldingsAtPriceIntro,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Expanded(child: ShimmerLoading(height: 30, borderRadius: 6)),
              SizedBox(width: 12),
              Expanded(child: ShimmerLoading(height: 30, borderRadius: 6)),
            ],
          ),
          const SizedBox(height: 16),
          const ShimmerLoading(height: 16, borderRadius: 8),
          SizedBox(height: context.spacing.lg),
          const ShimmerLoading(width: 180, height: 26, borderRadius: 6),
          const SizedBox(height: 8),
          const ShimmerLoading(width: 220, height: 10, borderRadius: 4),
        ],
      ),
    );
  }
}
