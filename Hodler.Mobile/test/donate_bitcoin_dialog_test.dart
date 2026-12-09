import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/donate_bitcoin_dialog.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:qr_flutter/qr_flutter.dart';

Future<void> _openDialog(
  WidgetTester tester, {
  Size size = const Size(1200, 1400),
  ThemeData? theme,
  Locale locale = const Locale('en'),
  FiatCurrency currency = FiatCurrency.usDollar,
  double? bitcoinPrice,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppThemes.darkTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDonateBitcoinDialog(
              context,
              currency: currency,
              bitcoinPrice: bitcoinPrice,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  test('the wallet hand-off omits an empty amount', () {
    expect(
      DonateBitcoinDialog.walletUri(),
      'bitcoin:${AppLinks.bitcoinDonationAddress}',
    );
    expect(
      DonateBitcoinDialog.walletUri(btcAmount: 0.00025),
      'bitcoin:${AppLinks.bitcoinDonationAddress}?amount=0.00025',
    );
    expect(
      DonateBitcoinDialog.walletUri(btcAmount: 1),
      'bitcoin:${AppLinks.bitcoinDonationAddress}?amount=1',
    );
    // A zero amount is not a payment request.
    expect(
      DonateBitcoinDialog.walletUri(btcAmount: 0),
      'bitcoin:${AppLinks.bitcoinDonationAddress}',
    );
  });

  testWidgets('the dialog shows a scannable code and a shortened address', (
    tester,
  ) async {
    await _openDialog(tester);

    expect(find.byType(QrImageView), findsOneWidget);
    expect(
      find.text(
        FormattingService.shorten(
          AppLinks.bitcoinDonationAddress,
          start: 12,
          end: 8,
        ),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
    expect(find.text('Open in wallet'), findsOneWidget);
    expect(find.text('Send with Bitcoin'), findsOneWidget);
  });

  testWidgets('copying puts the full address on the clipboard', (tester) async {
    final clipboard = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clipboard.add(call);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await _openDialog(tester);
    await tester.tap(find.byIcon(Icons.copy_rounded));
    await tester.pumpAndSettle();

    expect(clipboard, isNotEmpty);
    expect(
      (clipboard.last.arguments as Map)['text'],
      AppLinks.bitcoinDonationAddress,
    );
    expect(find.text('Copied to clipboard'), findsOneWidget);
  });

  testWidgets('a fiat preset prefills the bitcoin it buys', (tester) async {
    await _openDialog(tester, bitcoinPrice: 100000);

    // The tiles speak the user's currency, always with the bitcoin amount the
    // live price turns that fiat value into.
    expect(find.text(r'$25'), findsOneWidget);
    expect(find.text('≈ 0.00025000 BTC'), findsOneWidget);

    await tester.ensureVisible(find.text(r'$25'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(r'$25'));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, '0.00025000');
    // The same conversion feeds the wallet hand-off, which turns the field into
    // the payment request.
    expect(DonateBitcoinDialog.fiatToBitcoin(25, 100000), 0.00025);
    expect(DonateBitcoinDialog.fiatToBitcoin(25, null), isNull);
  });

  testWidgets('preset tiles follow the display currency', (tester) async {
    await _openDialog(tester, currency: FiatCurrency.euro, bitcoinPrice: 50000);

    expect(find.text('€25'), findsOneWidget);
    expect(find.text('≈ 0.00050000 BTC'), findsOneWidget);
    expect(find.text(r'$25'), findsNothing);
  });

  testWidgets('without a price the dialog keeps the manual amount field', (
    tester,
  ) async {
    // No dependency injection in this tree (and therefore no anonymous price
    // route): the presets are omitted instead of guessing a conversion.
    await _openDialog(tester);

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Prefill an amount (optional)'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Text && (widget.data?.startsWith('≈') ?? false),
      ),
      findsNothing,
    );
  });

  testWidgets('a phone opens the form as a bottom sheet', (tester) async {
    await _openDialog(tester, size: const Size(390, 844), bitcoinPrice: 100000);

    // A phone gets a sheet, not a phone-sized dialog floating in the page.
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Support Hodler'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('Open in wallet'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('a wide window keeps the centred dialog', (tester) async {
    await _openDialog(tester);

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('the sheet closes from its own control', (tester) async {
    await _openDialog(tester, size: const Size(390, 844));

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(QrImageView), findsNothing);
  });

  testWidgets('lays out right to left in Arabic on a phone', (tester) async {
    await _openDialog(
      tester,
      size: const Size(390, 844),
      locale: const Locale('ar'),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(QrImageView), findsOneWidget);
  });

  for (final entry in {
    'dark': AppThemes.darkTheme,
    'light': AppThemes.lightTheme,
  }.entries) {
    for (final size in const [Size(320, 640), Size(390, 844)]) {
      testWidgets(
        'lays out on a ${size.width.toInt()}px phone (${entry.key})',
        (tester) async {
          await _openDialog(
            tester,
            size: size,
            theme: entry.value,
            bitcoinPrice: 100000,
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(QrImageView), findsOneWidget);
          expect(find.text('Open in wallet'), findsOneWidget);
          expect(find.text(r'$25'), findsOneWidget);
        },
      );
    }
  }
}
