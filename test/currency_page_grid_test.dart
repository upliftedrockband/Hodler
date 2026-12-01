import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/features/settings/application/settings_bloc.dart';
import 'package:hodler/features/settings/data/settings_service.dart';
import 'package:hodler/features/settings/data/settings_storage_service.dart';
import 'package:hodler/features/settings/presentation/pages/currency_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

void main() {
  late SettingsBloc bloc;

  setUp(() {
    getIt.registerSingleton<NotificationService>(NotificationService());
    bloc = SettingsBloc(
      settingsService: SettingsService(Dio()),
      settingsStorage: _FakeStorage(),
    );
  });

  tearDown(() {
    getIt.reset();
    bloc.close();
  });

  Future<SliverGridDelegateWithFixedCrossAxisCount> pumpAt(
    WidgetTester tester,
    double width,
  ) async {
    tester.view.physicalSize = Size(width, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      BlocProvider<SettingsBloc>.value(
        value: bloc,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CurrencyPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final grid = tester.widget<GridView>(find.byType(GridView));
    return grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
  }

  testWidgets('currencies form a complete grid on phone, tablet and desktop', (
    tester,
  ) async {
    final currencyCount = FiatCurrency.values.length - 1; // without `none`

    // Two, three and four columns all divide the twelve currencies evenly, so
    // every row is complete at every supported width.
    for (final (width, columns) in [(390.0, 2), (820.0, 3), (1440.0, 4)]) {
      final delegate = await pumpAt(tester, width);
      expect(delegate.crossAxisCount, columns, reason: 'width $width');
      expect(currencyCount % columns, 0, reason: 'width $width');

      final grid = tester.widget<GridView>(find.byType(GridView));
      final childCount = (grid.childrenDelegate as SliverChildBuilderDelegate)
          .estimatedChildCount;
      expect(childCount, currencyCount);
    }
  });
}

class _FakeStorage implements SettingsStorageService {
  @override
  Future<CachedSettings?> getSettings() async => null;

  @override
  Future<void> saveSettings(CachedSettings settings) async {}

  @override
  Future<void> clearSettings() async {}
}
