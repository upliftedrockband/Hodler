import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/wallets/presentation/wallet_avatar.dart';
import 'package:hodler/features/wallets/presentation/wallet_edit_sheet.dart';
import 'package:hodler/l10n/app_localizations.dart';

const _address = 'bc1qh3z8k2vq7m4x9p6r5t0n2w8c4j7d6s5f9g3h2k';

BitcoinWalletDto _wallet({String icon = '3', String? brand}) => BitcoinWalletDto(
  id: 'w1',
  walletName: 'Coldcard',
  addresses: const [_address],
  balance: 0.2845,
  connectedDate: DateTime(2024, 3, 12),
  transactions: const [],
  icon: icon,
  color: '#FC9E30',
  brand: brand,
);

Future<void> _pumpSheet(WidgetTester tester, BitcoinWalletDto wallet) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemes.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: WalletEditSheet(wallet: wallet)),
    ),
  );
  await tester.pumpAndSettle();

  // The avatar at the top of the sheet opens the picker.
  await tester.tap(find.byType(WalletAvatar).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the original wallet logo stays available after a custom avatar', (
    tester,
  ) async {
    // The wallet was connected as a Coldcard and has since been given a custom
    // icon; the brand mark is still stored on the wallet.
    await _pumpSheet(tester, _wallet(icon: '3', brand: 'brand:coldcard'));

    expect(find.text('Use wallet logo'), findsOneWidget);
  });

  testWidgets('a wallet without a brand offers no wallet logo option', (
    tester,
  ) async {
    await _pumpSheet(tester, _wallet(icon: '3'));

    expect(find.text('Use wallet logo'), findsNothing);
  });
}
