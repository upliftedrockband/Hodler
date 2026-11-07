import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/data/portfolio_service.dart';
import 'package:hodler/features/wallets/presentation/wallet_connection_form.dart';
import 'package:hodler/l10n/app_localizations.dart';

Future<void> _pumpForm(
  WidgetTester tester, {
  Size size = const Size(400, 800),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    BlocProvider<PortfolioBloc>.value(
      value: PortfolioBloc(PortfolioService(Dio())),
      child: MaterialApp(
        theme: AppThemes.darkTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: ConnectWalletForm()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'shows the treat transactions as investments option with info text',
      (tester) async {
    await _pumpForm(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Treat transactions as investments'), findsOneWidget);
    expect(
      find.textContaining('Incoming transactions count as buys'),
      findsOneWidget,
    );

    final checkbox = tester.widget<CheckboxListTile>(
      find.byType(CheckboxListTile),
    );
    expect(checkbox.value, isFalse);
  });

  testWidgets('toggles the treat transactions as investments option',
      (tester) async {
    await _pumpForm(tester);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();

    final checkbox = tester.widget<CheckboxListTile>(
      find.byType(CheckboxListTile),
    );
    expect(checkbox.value, isTrue);
  });

  testWidgets('scrolls instead of overflowing on short screens',
      (tester) async {
    await _pumpForm(tester, size: const Size(400, 480));

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsWidgets);
  });
}
