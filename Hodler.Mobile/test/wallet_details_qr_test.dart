import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/wallets/presentation/wallet_details_page.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:qr_flutter/qr_flutter.dart';

const _address = 'bc1qh3z8k2vq7m4x9p6r5t0n2w8c4j7d6s5f9g3h2k';

BitcoinWalletDto _wallet() => BitcoinWalletDto(
  id: 'w1',
  walletName: 'Coldcard',
  addresses: const [_address],
  balance: 0.42135678,
  connectedDate: DateTime(2024, 3, 12),
  lastSynced: DateTime(2026, 11, 27, 9, 41),
  transactions: const [],
  totalTransactionCount: 42,
  icon: 'bitcoin',
  color: '#FC9E30',
);

Future<void> _pump(WidgetTester tester, ThemeData theme) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: WalletDetailsPage(wallet: _wallet()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final theme in {
    'dark': AppThemes.darkTheme,
    'light': AppThemes.lightTheme,
  }.entries) {
    testWidgets('QR plate opens a readable code of the address (${theme.key})', (
      tester,
    ) async {
      await _pump(tester, theme.value);

      final plate = find.byType(QrImageView);
      expect(plate, findsOneWidget);

      await tester.tap(plate);
      await tester.pumpAndSettle();

      // The dialog repeats the plate at a size meant for scanning and shows
      // the full address, not the shortened one on the page.
      expect(find.byType(QrImageView), findsNWidgets(2));
      expect(find.text(_address), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Copy'),
        ),
        findsOneWidget,
      );
      expect(
        tester.getSize(find.byType(QrImageView).last).width,
        greaterThan(200),
      );

      await tester.tap(find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Close'),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(QrImageView), findsOneWidget);
    });
  }
}
