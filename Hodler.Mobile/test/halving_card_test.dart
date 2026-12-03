import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/insights/data/insights_service.dart';
import 'package:hodler/features/insights/domain/halving_cycle.dart';
import 'package:hodler/features/insights/presentation/widgets/halving_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

const _eur = FiatCurrency.euro;

final _prices = [
  for (final halving in HalvingCycle.completed)
    HalvingPrices(
      halving: halving,
      onHalvingDay: const FiatAmountDto(amount: 12000, fiatCurrency: _eur),
      oneYearLater: const FiatAmountDto(amount: 26000, fiatCurrency: _eur),
      changePercentage: 116.7,
    ),
];

Widget _app(double width) => MaterialApp(
  theme: AppThemes.darkTheme,
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: SingleChildScrollView(
      child: SizedBox(
        width: width,
        child: HalvingCard(currency: _eur, prices: _prices),
      ),
    ),
  ),
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets('drops the next-halving date under its label on a narrow card', (
    tester,
  ) async {
    await tester.pumpWidget(_app(320));
    await tester.pumpAndSettle();

    final label = tester.getTopLeft(find.text(l10n.insightsNextHalving));
    final value = tester.getTopLeft(
      find.text(l10n.insightsNextHalvingValue),
    );

    expect(value.dy, greaterThan(label.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the next-halving date beside the label on a wide card', (
    tester,
  ) async {
    await tester.pumpWidget(_app(640));
    await tester.pumpAndSettle();

    final label = tester.getTopLeft(find.text(l10n.insightsNextHalving));
    final value = tester.getTopLeft(
      find.text(l10n.insightsNextHalvingValue),
    );

    expect((value.dy - label.dy).abs(), lessThan(8));
    expect(value.dx, greaterThan(label.dx));
    expect(tester.takeException(), isNull);
  });
}
