import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';
import 'package:hodler/features/exchange/presentation/connected_exchanges.dart';
import 'package:hodler/features/wallets/presentation/connected_wallets.dart';
import 'package:hodler/features/wallets/presentation/wallet_card_view.dart';
import 'package:hodler/l10n/app_localizations.dart';

BitcoinWalletDto _wallet(int index) => BitcoinWalletDto(
  id: 'wallet-$index',
  walletName: 'Wallet $index',
  addresses: ['bc1qwallet$index'],
  balance: 0.1 * index,
  connectedDate: DateTime(2024, 1, index + 1),
  lastSynced: DateTime(2026, 11, 27, 9, 41),
  transactions: const [],
  icon: 'bitcoin',
  color: '#FC9E30',
);

ExchangeDto _exchange(int index) => ExchangeDto(
  id: 'exchange-$index',
  cryptoExchangeId: index.isEven
      ? CryptoExchangeId.kraken
      : CryptoExchangeId.bitPanda,
  name: 'Exchange $index',
  connectedSince: DateTime(2024, 1, index + 1),
  lastSynced: DateTime(2026, 11, 27, 9, 41),
  maskedApiKey: '****$index',
);

Future<void> _pump(WidgetTester tester, Widget section) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemes.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(width: 420, child: section),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final wallets = [for (var i = 1; i <= 5; i++) _wallet(i)];

  testWidgets('caps the dashboard wallet section and offers "See all"', (
    tester,
  ) async {
    var seeAllTapped = 0;
    await _pump(
      tester,
      ConnectedWallets(
        wallets: wallets,
        maxVisible: 3,
        onSeeAll: () => seeAllTapped++,
        onDisconnect: (_) {},
        onEdit: (_) {},
      ),
    );

    expect(find.byType(WalletCardView), findsNWidgets(3));
    expect(find.text('See all'), findsOneWidget);

    await tester.tap(find.text('See all'));
    expect(seeAllTapped, 1);
  });

  testWidgets('shows no "See all" when every wallet fits', (tester) async {
    await _pump(
      tester,
      ConnectedWallets(
        wallets: wallets.take(2).toList(),
        maxVisible: 3,
        onSeeAll: () {},
        onDisconnect: (_) {},
        onEdit: (_) {},
      ),
    );

    expect(find.byType(WalletCardView), findsNWidgets(2));
    expect(find.text('See all'), findsNothing);
  });

  testWidgets('the all-wallets page drops the section header', (tester) async {
    await _pump(
      tester,
      ConnectedWallets(
        wallets: wallets,
        showHeader: false,
        onDisconnect: (_) {},
        onEdit: (_) {},
      ),
    );

    expect(find.byType(WalletCardView), findsNWidgets(5));
    expect(find.text('Connected Wallets'), findsNothing);
  });

  testWidgets('caps exchanges and offers "See all" on the same rule', (
    tester,
  ) async {
    var seeAllTapped = 0;
    await _pump(
      tester,
      ConnectedExchanges(
        exchanges: [for (var i = 1; i <= 4; i++) _exchange(i)],
        maxVisible: 3,
        onSeeAll: () => seeAllTapped++,
        onDisconnect: (_, _) {},
      ),
    );

    expect(find.text('Exchange 4'), findsNothing);
    expect(find.text('Exchange 1'), findsOneWidget);
    expect(find.text('See all'), findsOneWidget);

    await tester.tap(find.text('See all'));
    expect(seeAllTapped, 1);
  });
}
