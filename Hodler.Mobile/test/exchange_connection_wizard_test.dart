import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/supported_locale.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';
import 'package:hodler/features/exchange/domain/exchange_data.dart';
import 'package:hodler/features/exchange/presentation/exchange_connection_wizard.dart';
import 'package:hodler/l10n/app_localizations.dart';

Widget _wrap({
  required void Function(
    CryptoExchangeId exchangeType,
    String apiKey,
    String? secret,
    String? passphrase,
  )
  onConnect,
}) {
  return MaterialApp(
    theme: AppThemes.darkTheme,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: SupportedLocale.supportedLocales,
    home: Scaffold(body: ExchangeConnectionWizard(onConnect: onConnect)),
  );
}

void main() {
  testWidgets('lists every supported exchange without overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(onConnect: (_, _, _, _) {}));
    await tester.pumpAndSettle();

    for (final exchange in ExchangeData.selectable) {
      expect(
        find.text(exchange.name, skipOffstage: false),
        findsWidgets,
        reason: '${exchange.name} is missing from the picker',
      );
    }

    for (final exchange in ExchangeData.getAllExchanges().where(
      (exchange) => !exchange.isSupported,
    )) {
      expect(
        find.text(exchange.name, skipOffstage: false),
        findsNothing,
        reason:
            '${exchange.name} cannot import a trade history and must not be offered',
      );
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('asks for the passphrase of an exchange that needs one', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.pumpWidget(_wrap(onConnect: (_, _, _, _) {}));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bitget'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.next));
    await tester.pumpAndSettle();

    expect(find.text(l10n.passphrase), findsOneWidget);
    expect(find.text(l10n.apiSecret), findsOneWidget);
  });

  testWidgets('does not ask for a passphrase when the exchange has none', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.pumpWidget(_wrap(onConnect: (_, _, _, _) {}));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Binance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.next));
    await tester.pumpAndSettle();

    expect(find.text(l10n.apiSecret), findsOneWidget);
    expect(find.text(l10n.passphrase), findsNothing);
  });
}
