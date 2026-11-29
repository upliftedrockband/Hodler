import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/dashboard/presentation/metrics_card.dart';
import 'package:hodler/features/settings/application/settings_bloc.dart';
import 'package:hodler/features/settings/data/settings_service.dart';
import 'package:hodler/features/settings/data/settings_storage_service.dart';
import 'package:hodler/l10n/app_localizations.dart';

class _FakeSettingsStorage implements SettingsStorageService {
  @override
  Future<CachedSettings?> getSettings() async => null;

  @override
  Future<void> saveSettings(CachedSettings settings) async {}

  @override
  Future<void> clearSettings() async {}
}

PortfolioSummaryDto _summary({
  required double returnAmount,
  required double returnPercentage,
}) {
  const currency = FiatCurrency.usDollar;
  FiatAmountDto fiat(double amount) =>
      FiatAmountDto(amount: amount, fiatCurrency: currency);

  return PortfolioSummaryDto(
    fiatNetInvested: fiat(10000),
    totalBitcoin: 0.5,
    currentBitcoinPrice: fiat(80000),
    portfolioValue: fiat(40000),
    fiatReturnOnInvestment: fiat(returnAmount),
    fiatReturnOnInvestmentPercentage: returnPercentage,
    averageBitcoinPrice: fiat(20000),
    taxFreeFiatAmount: fiat(1000),
    taxFreeFiatAmountPercentage: 10,
  );
}

Widget _app(PortfolioSummaryDto summary, ThemeData theme) => MaterialApp(
  theme: theme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: 800,
        child: BlocProvider<SettingsBloc>(
          create: (_) => SettingsBloc(
            settingsService: SettingsService(Dio()),
            settingsStorage: _FakeSettingsStorage(),
          ),
          child: PortfolioMetricsCard(summary: summary),
        ),
      ),
    ),
  ),
);

Future<void> _pump(
  WidgetTester tester, {
  required double returnAmount,
  required double returnPercentage,
  required ThemeData theme,
}) async {
  await tester.pumpWidget(
    _app(
      _summary(
        returnAmount: returnAmount,
        returnPercentage: returnPercentage,
      ),
      theme,
    ),
  );
  await tester.pumpAndSettle();
}

Finder _totalPlAmount() => find.textContaining('1,200.00');

void main() {
  group('Tax-free amount is a neutral metric', () {
    testWidgets('paints the amount in the neutral on-surface colour', (
      tester,
    ) async {
      // The tax-free amount is always positive, so a green (gain) tint would
      // imply a direction the figure does not have. It is a plain metric.
      await _pump(
        tester,
        returnAmount: 1200,
        returnPercentage: 12,
        theme: AppThemes.darkTheme,
      );

      final amount = tester.widget<Text>(find.textContaining('1,000.00'));
      expect(amount.style?.color, AppThemes.darkTheme.colorScheme.onSurface);
      expect(amount.style?.color, isNot(AppThemes.positiveColor(
        tester.element(find.textContaining('1,000.00')),
      )));
    });
  });

  group('Total P/L colour follows the amount on screen', () {
    testWidgets('paints a negative amount in red when the percentage is 0', (
      tester,
    ) async {
      // The percentage can land on 0 (or -0.0) while the amount is already a
      // loss. The figure on screen must never read as a gain.
      await _pump(
        tester,
        returnAmount: -1200,
        returnPercentage: 0,
        theme: AppThemes.darkTheme,
      );

      final amount = tester.widget<Text>(_totalPlAmount());
      expect(amount.style?.color, AppThemes.error);
      expect(find.byIcon(Icons.trending_down_rounded), findsOneWidget);
      expect(find.byIcon(Icons.trending_up_rounded), findsNothing);
    });

    testWidgets('paints a negative amount in red when the percentage agrees', (
      tester,
    ) async {
      await _pump(
        tester,
        returnAmount: -1200,
        returnPercentage: -12,
        theme: AppThemes.darkTheme,
      );

      final amount = tester.widget<Text>(_totalPlAmount());
      expect(amount.style?.color, AppThemes.error);
    });

    testWidgets('paints a gain in the contrast-safe success colour', (
      tester,
    ) async {
      await _pump(
        tester,
        returnAmount: 1200,
        returnPercentage: 12,
        theme: AppThemes.darkTheme,
      );

      final amount = tester.widget<Text>(_totalPlAmount());
      expect(amount.style?.color, AppThemes.success);
      expect(find.byIcon(Icons.trending_up_rounded), findsOneWidget);
    });

    testWidgets('uses the dark red on the light theme, not the fill red', (
      tester,
    ) async {
      await _pump(
        tester,
        returnAmount: -1200,
        returnPercentage: 0,
        theme: AppThemes.lightTheme,
      );

      final amount = tester.widget<Text>(_totalPlAmount());
      expect(amount.style?.color, AppThemes.errorOnLight);
    });
  });
}
