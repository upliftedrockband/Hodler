import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/yearly_performance_dto.dart';
import 'package:hodler/features/dashboard/presentation/yearly_chart.dart';
import 'package:hodler/l10n/app_localizations.dart';

Widget _app(Widget child) => MaterialApp(
  theme: AppThemes.darkTheme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Center(child: SizedBox(width: 360, child: child)),
  ),
);

YearlyPerformanceDto _year({
  required int year,
  required double delta,
  required double percent,
  required double yearEnd,
}) {
  return YearlyPerformanceDto(
    year: year,
    fiatDelta: delta,
    percentageChange: percent,
    yearEndValue: FiatAmountDto(
      amount: yearEnd,
      fiatCurrency: FiatCurrency.usDollar,
    ),
    fiatNetInvested: FiatAmountDto(
      amount: yearEnd - delta,
      fiatCurrency: FiatCurrency.usDollar,
    ),
  );
}

void main() {
  testWidgets('gain and loss bars are attached to the baseline', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        YearlyPerformanceChart(
          years: [
            _year(year: 2024, delta: 500, percent: 50, yearEnd: 1500),
            _year(year: 2025, delta: -300, percent: -20, yearEnd: 1200),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final baseline = tester.getRect(
      find.byKey(const ValueKey('yearly-baseline')),
    );
    final gain = tester.getRect(
      find.descendant(
        of: find.byKey(const ValueKey('yearly-bar-2024')),
        matching: find.byType(Container),
      ),
    );
    final loss = tester.getRect(
      find.descendant(
        of: find.byKey(const ValueKey('yearly-bar-2025')),
        matching: find.byType(Container),
      ),
    );

    // Gains sit on top of the baseline, losses hang from it.
    expect(gain.bottom, closeTo(baseline.top, 0.5));
    expect(loss.top, closeTo(baseline.bottom, 0.5));
    expect(gain.top, lessThan(baseline.top));
    expect(loss.bottom, greaterThan(baseline.top));
  });

  testWidgets('hovering a bar shows the year percentage', (tester) async {
    await tester.pumpWidget(
      _app(
        YearlyPerformanceChart(
          years: [
            _year(year: 2024, delta: 500, percent: 50, yearEnd: 1500),
            _year(year: 2025, delta: -300, percent: -20, yearEnd: 1200),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await tester.pump();
    await gesture.moveTo(
      tester.getCenter(find.byKey(const ValueKey('yearly-bar-2024'))),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('2024 \u00B7 +50.00%'), findsOneWidget);
  });

  testWidgets('long pressing a bar shows the year percentage', (tester) async {
    await tester.pumpWidget(
      _app(
        YearlyPerformanceChart(
          years: [
            _year(year: 2024, delta: 500, percent: 50, yearEnd: 1500),
            _year(year: 2025, delta: -300, percent: -20, yearEnd: 1200),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.byKey(const ValueKey('yearly-bar-2025')));
    await tester.pumpAndSettle();

    expect(find.text('2025 \u00B7 -20.00%'), findsOneWidget);
  });
}
