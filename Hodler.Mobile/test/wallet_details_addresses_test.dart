import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/wallets/presentation/wallet_details_page.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:qr_flutter/qr_flutter.dart';

const _addresses = [
  'bc1qalpha1234567890abcdefghijklmnopqrstu0001',
  'bc1qbravo1234567890abcdefghijklmnopqrstu0002',
  'bc1qcharlie1234567890abcdefghijklmnopqrs0003',
  'bc1qdelta1234567890abcdefghijklmnopqrst0004',
  'bc1qecho1234567890abcdefghijklmnopqrstu0005',
  'bc1qfoxtrot1234567890abcdefghijklmnopqrs0006',
];

String _short(String address) =>
    '${address.substring(0, 6)}...${address.substring(address.length - 4)}';

BitcoinWalletDto _wallet({List<String> addresses = _addresses}) =>
    BitcoinWalletDto(
      id: 'w1',
      walletName: 'Coldcard',
      addresses: addresses,
      balance: 0.42135678,
      connectedDate: DateTime(2024, 3, 12),
      lastSynced: DateTime(2026, 11, 27, 9, 41),
      transactions: const [],
      totalTransactionCount: 42,
      icon: 'bitcoin',
      color: '#FC9E30',
    );

Future<void> _pump(WidgetTester tester, BitcoinWalletDto wallet) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemes.darkTheme,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: WalletDetailsPage(wallet: wallet),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists every known address and opens the rest in a sheet', (
    tester,
  ) async {
    await _pump(tester, _wallet());

    expect(find.text('PUBLIC ADDRESSES'), findsOneWidget);
    expect(find.text('6 addresses'), findsOneWidget);

    // The first four stay inline; the rest are behind the sheet action.
    for (final address in _addresses.take(4)) {
      expect(find.text(_short(address)), findsOneWidget);
    }
    expect(find.text(_short(_addresses[4])), findsNothing);
    expect(find.text('Show all addresses'), findsOneWidget);

    await tester.ensureVisible(find.text('Show all addresses'));
    await tester.pump();
    await tester.tap(find.text('Show all addresses'));
    await tester.pumpAndSettle();

    // The sheet keeps the rows behind it, so hidden entries appear once and
    // the already visible ones simply exist twice.
    for (final address in _addresses.skip(4)) {
      expect(find.text(_short(address)), findsOneWidget);
    }
    expect(find.byTooltip(_addresses.last), findsWidgets);
  });

  testWidgets('handles a wallet without addresses', (tester) async {
    await _pump(tester, _wallet(addresses: const []));

    expect(find.text('No address on file'), findsOneWidget);
    expect(find.text('0 addresses'), findsNothing);
    expect(find.byType(QrImageView), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
