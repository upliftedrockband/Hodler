import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/application/network_bloc.dart';
import 'package:hodler/core/application/privacy_cubit.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/yearly_performance_dto.dart';
import 'package:hodler/features/dashboard/presentation/portfolio_header_card.dart';
import 'package:hodler/features/dashboard/presentation/yearly_chart.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/transaction_details_page.dart';
import 'package:hodler/features/transactions/presentation/transaction_row.dart';
import 'package:hodler/features/wallets/presentation/wallet_card_view.dart';
import 'package:hodler/features/wallets/presentation/wallet_details_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

const _address = 'bc1qh3z8k2vq7m4x9p6r5t0n2w8c4j7d6s5f9g3h2k';

BitcoinWalletDto _wallet() => BitcoinWalletDto(
  id: 'w1',
  walletName: 'Coldcard',
  addresses: const [_address],
  balance: 0.2845,
  connectedDate: DateTime(2024, 3, 12),
  lastSynced: DateTime(2026, 11, 27, 9, 41),
  transactions: const [],
  icon: 'bitcoin',
  color: '#FC9E30',
);

Widget _app(Widget child) => MaterialApp(
  theme: AppThemes.darkTheme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Center(child: SizedBox(width: 360, child: child)),
  ),
);

Future<void> _pumpWallet(
  WidgetTester tester, {
  required bool valuesHidden,
  FiatAmountDto? price,
}) async {
  await tester.pumpWidget(
    _app(
      WalletCardView(
        wallet: _wallet(),
        currentBitcoinPrice: price,
        onDismissed: () {},
        onEdit: () {},
        valuesHidden: valuesHidden,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  const price = FiatAmountDto(
    amount: 100000,
    fiatCurrency: FiatCurrency.usDollar,
  );

  group('PrivacyText', () {
    testWidgets('swaps the figure for the fixed mask', (tester) async {
      await tester.pumpWidget(
        _app(
          PrivacyText(
            '\$42,000.00',
            hidden: true,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      );

      expect(find.text(privacyMask), findsOneWidget);
      expect(find.text('\$42,000.00'), findsNothing);
    });

    testWidgets('shows the figure while privacy mode is off', (tester) async {
      await tester.pumpWidget(
        _app(
          PrivacyText(
            '\$42,000.00',
            hidden: false,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      );

      expect(find.text('\$42,000.00'), findsOneWidget);
      expect(find.text(privacyMask), findsNothing);
    });

    testWidgets('announces the masked state instead of dots', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          PrivacyText(
            '\$42,000.00',
            hidden: true,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Values hidden'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('WalletCardView privacy mode', () {
    testWidgets('masks the balance and its fiat estimate', (tester) async {
      await _pumpWallet(tester, valuesHidden: true, price: price);

      expect(find.text(privacyMask), findsNWidgets(2));
      expect(find.text('₿0.2845'), findsNothing);
      expect(find.text('\$28,450.00'), findsNothing);
      // The identity of the wallet stays readable.
      expect(find.text('Coldcard'), findsOneWidget);
    });

    testWidgets('keeps the unknown-price dash when there is no figure', (
      tester,
    ) async {
      await _pumpWallet(tester, valuesHidden: true);

      expect(find.text('\u2014'), findsOneWidget);
      expect(find.text(privacyMask), findsOneWidget);
    });

    testWidgets('shows both figures while privacy mode is off', (tester) async {
      await _pumpWallet(tester, valuesHidden: false, price: price);

      expect(find.text('₿0.2845'), findsOneWidget);
      expect(find.text('\$28,450.00'), findsOneWidget);
      expect(find.text(privacyMask), findsNothing);
    });
  });

  final chart = PortfolioChartLoaded(
    spots: ChartSpotDto.generateTestData(),
    portfolioValueInFiat: const FiatAmountDto(
      amount: 1050,
      fiatCurrency: FiatCurrency.usDollar,
    ),
    fiatReturnOnInvestmentPercentage: 5,
    yearlyPerformance: [
      YearlyPerformanceDto(
        year: 2024,
        fiatDelta: 2400,
        percentageChange: 24,
        yearEndValue: const FiatAmountDto(
          amount: 82450,
          fiatCurrency: FiatCurrency.usDollar,
        ),
        fiatNetInvested: const FiatAmountDto(
          amount: 60000,
          fiatCurrency: FiatCurrency.usDollar,
        ),
      ),
      YearlyPerformanceDto(
        year: 2025,
        fiatDelta: -840,
        percentageChange: -8,
        yearEndValue: const FiatAmountDto(
          amount: 128450,
          fiatCurrency: FiatCurrency.usDollar,
        ),
        fiatNetInvested: const FiatAmountDto(
          amount: 98000,
          fiatCurrency: FiatCurrency.usDollar,
        ),
      ),
    ],
  );

  group('PortfolioHeaderCard privacy mode', () {
    setUp(() {
      if (!getIt.isRegistered<NetworkBloc>()) {
        getIt.registerSingleton<NetworkBloc>(NetworkBloc());
      }
    });

    tearDown(() async {
      if (getIt.isRegistered<NetworkBloc>()) {
        await getIt<NetworkBloc>().close();
        await getIt.reset();
      }
    });

    testWidgets('masks the value, today delta and return chip', (tester) async {
      await tester.pumpWidget(
        _app(PortfolioHeaderCard(data: chart, valuesHidden: true)),
      );
      await tester.pumpAndSettle();

      expect(find.text(privacyMask), findsNWidgets(3));
      expect(find.textContaining('\$'), findsNothing);
      expect(find.text('Values hidden'), findsOneWidget);
      // The period control stays mounted so the card does not jump.
      expect(find.text('1W'), findsOneWidget);
    });

    testWidgets('shows the figures while privacy mode is off', (tester) async {
      await tester.pumpWidget(
        _app(PortfolioHeaderCard(data: chart, valuesHidden: false)),
      );
      await tester.pumpAndSettle();

      expect(find.text(privacyMask), findsNothing);
      expect(find.text('Values hidden'), findsNothing);
      expect(find.textContaining('\$1,050.00'), findsOneWidget);
    });

    testWidgets('an empty portfolio shows no NaN and no return chip', (
      tester,
    ) async {
      const zero = FiatAmountDto(amount: 0, fiatCurrency: FiatCurrency.usDollar);
      final emptyChart = PortfolioChartLoaded(
        spots: [
          ChartSpotDto(
            date: DateTime.now().subtract(const Duration(days: 1)),
            portfolioValue: zero,
          ),
          ChartSpotDto(date: DateTime.now(), portfolioValue: zero),
        ],
        portfolioValueInFiat: zero,
        fiatReturnOnInvestmentPercentage: 0,
        yearlyPerformance: const [],
      );
      await tester.pumpWidget(
        _app(PortfolioHeaderCard(data: emptyChart, valuesHidden: false)),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('NaN'), findsNothing);
      expect(find.byIcon(Icons.trending_up_rounded), findsNothing);
      expect(find.byIcon(Icons.trending_down_rounded), findsNothing);
      expect(find.textContaining('\$0.00'), findsWidgets);
    });
  });

  group('TransactionRow privacy mode', () {
    final transaction = TransactionInfoDto(
      id: 't1',
      timestamp: DateTime(2025, 3, 1, 12),
      btcAmount: 0.2845,
      fiatAmount: const FiatAmountDto(
        amount: 28450,
        fiatCurrency: FiatCurrency.usDollar,
      ),
      marketPrice: const FiatAmountDto(
        amount: 100000,
        fiatCurrency: FiatCurrency.usDollar,
      ),
      type: TransactionType.buy,
    );

    testWidgets('masks both amount columns', (tester) async {
      await tester.pumpWidget(
        _app(TransactionRow(transaction, valuesHidden: true)),
      );
      await tester.pumpAndSettle();

      expect(find.text(privacyMask), findsNWidgets(2));
      expect(find.textContaining('0.2845'), findsNothing);
      expect(find.textContaining('28,450'), findsNothing);
    });

    testWidgets('shows the amounts while privacy mode is off', (tester) async {
      await tester.pumpWidget(
        _app(TransactionRow(transaction, valuesHidden: false)),
      );
      await tester.pumpAndSettle();

      expect(find.text(privacyMask), findsNothing);
      expect(find.textContaining('0.2845'), findsOneWidget);
    });
  });

  group('YearlyPerformanceChart privacy mode', () {
    testWidgets('replaces the bars with the hidden placeholder', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          YearlyPerformanceChart(
            years: chart.yearlyPerformance,
            valuesHidden: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Values hidden'), findsOneWidget);
      // The axis labels are not figures and stay readable.
      expect(find.text('2024'), findsOneWidget);
      expect(find.text('2025'), findsOneWidget);
    });

    testWidgets('renders the bars while privacy mode is off', (tester) async {
      await tester.pumpWidget(
        _app(
          YearlyPerformanceChart(
            years: chart.yearlyPerformance,
            valuesHidden: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Values hidden'), findsNothing);
      expect(find.text('2024'), findsOneWidget);
    });
  });

  group('app-wide privacy mode', () {
    setUp(() async {
      await getIt.reset();
      getIt.registerSingleton<PrivacyCubit>(PrivacyCubit());
    });

    tearDown(() async {
      await getIt.reset();
    });

    Widget app(Widget child) => MaterialApp(
      theme: AppThemes.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

    testWidgets('a toggle outside the dashboard masks that screen too', (
      tester,
    ) async {
      await tester.pumpWidget(app(WalletDetailsPage(wallet: _wallet())));
      await tester.pumpAndSettle();

      expect(find.textContaining('0.2845'), findsOneWidget);

      // The eye lives in the wallet page app bar, proof the flag is shared
      // rather than dashboard-local.
      await tester.tap(find.byTooltip('Hide values'));
      await tester.pumpAndSettle();

      expect(getIt<PrivacyCubit>().state, isTrue);
      expect(find.text(privacyMask), findsOneWidget);
      expect(find.textContaining('0.2845'), findsNothing);
    });

    testWidgets('one shared flag masks detail pages opened elsewhere', (
      tester,
    ) async {
      getIt<PrivacyCubit>().setHidden(true);

      final transaction = TransactionInfoDto(
        id: 'a1b2c3',
        timestamp: DateTime(2025, 3, 1, 12),
        btcAmount: 0.5,
        fiatAmount: const FiatAmountDto(
          amount: 42000,
          fiatCurrency: FiatCurrency.usDollar,
        ),
        marketPrice: const FiatAmountDto(
          amount: 84000,
          fiatCurrency: FiatCurrency.usDollar,
        ),
        type: TransactionType.buy,
      );

      await tester.pumpWidget(
        app(TransactionDetailsPage(transaction: transaction)),
      );
      await tester.pumpAndSettle();

      // Amount in BTC, its fiat estimate, the unit price and the total cost.
      expect(find.text(privacyMask), findsNWidgets(4));
      expect(find.textContaining('42,000'), findsNothing);
      expect(find.textContaining('84,000'), findsNothing);
      // Identity stays readable: date, source and tx hash.
      expect(find.textContaining('Mar 2025'), findsOneWidget);
    });

    testWidgets('shows the figures again once the flag clears', (tester) async {
      getIt<PrivacyCubit>().setHidden(true);
      await tester.pumpWidget(app(WalletDetailsPage(wallet: _wallet())));
      await tester.pumpAndSettle();
      expect(find.text(privacyMask), findsOneWidget);

      getIt<PrivacyCubit>().setHidden(false);
      await tester.pumpAndSettle();

      expect(find.text(privacyMask), findsNothing);
      expect(find.textContaining('0.2845'), findsOneWidget);
    });

    testWidgets('the details screen and its toggle fit a phone width', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      getIt<PrivacyCubit>().setHidden(true);

      await tester.pumpWidget(
        app(
          TransactionDetailsPage(
            transaction: TransactionInfoDto(
              id: 'a1b2c3',
              timestamp: DateTime(2025, 3, 1, 12),
              btcAmount: 0.5,
              fiatAmount: const FiatAmountDto(
                amount: 42000,
                fiatCurrency: FiatCurrency.usDollar,
              ),
              marketPrice: const FiatAmountDto(
                amount: 84000,
                fiatCurrency: FiatCurrency.usDollar,
              ),
              type: TransactionType.buy,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Show values'), findsOneWidget);
    });
  });
}
