import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/wallets/presentation/wallet_card_view.dart';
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

Future<void> _pump(
  WidgetTester tester, {
  ThemeData? theme,
  FiatAmountDto? price,
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppThemes.darkTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: WalletCardView(
              wallet: _wallet(),
              currentBitcoinPrice: price,
              onDismissed: () {},
            ),
          ),
        ),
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

  testWidgets('prices the wallet and drops the shortened address', (
    tester,
  ) async {
    await _pump(tester, price: price);

    // 0.2845 BTC at $100,000 is $28,450.
    expect(find.text('\$28,450.00'), findsOneWidget);
    expect(find.text('₿0.2845'), findsOneWidget);
    expect(find.textContaining('bc1q'), findsNothing);
    expect(find.textContaining('Last Synced'), findsOneWidget);
  });

  testWidgets('does not invent a value before the price is known', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('\u2014'), findsOneWidget);
    expect(find.text('₿0.2845'), findsOneWidget);
  });

  testWidgets('uses the light theme accent for the value', (tester) async {
    await _pump(tester, theme: AppThemes.lightTheme, price: price);

    final value = tester.widget<Text>(find.text('\$28,450.00'));
    expect(value.style?.color, AppThemes.primaryOnLight);
  });

  testWidgets('mirrors the row affordance in RTL', (tester) async {
    await _pump(tester, price: price, locale: const Locale('ar'));

    expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('pairs the value and the balance on one baseline', (
    tester,
  ) async {
    await _pump(tester, price: price);

    final fiat = find.text('\$28,450.00');
    final bitcoin = find.text('₿0.2845');
    final chevron = find.byIcon(Icons.chevron_right);

    // Same line, value first, balance closing it. The nearest Row above each
    // amount is the shared pair, and that pair sits on a baseline.
    final pair = find.ancestor(of: fiat, matching: find.byType(Row)).first;
    expect(find.descendant(of: pair, matching: bitcoin), findsOneWidget);
    expect(
      tester.widget<Row>(pair).crossAxisAlignment,
      CrossAxisAlignment.baseline,
    );
    expect(tester.getTopLeft(fiat).dx, lessThan(tester.getTopLeft(bitcoin).dx));

    // The value starts at the reading edge, level with the wallet name.
    expect(
      tester.getTopLeft(fiat).dx,
      closeTo(tester.getTopLeft(find.text('Coldcard')).dx, 0.5),
    );

    // The balance clears the chevron instead of crowding it.
    expect(
      tester.getTopRight(bitcoin).dx,
      lessThanOrEqualTo(tester.getTopLeft(chevron).dx - 8),
    );
  });
}
