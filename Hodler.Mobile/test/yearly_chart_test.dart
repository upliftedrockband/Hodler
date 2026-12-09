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

  testWidgets('a lone year draws one slim bar centred in the card', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        YearlyPerformanceChart(
          years: [_year(year: 2026, delta: -1200, percent: -12, yearEnd: 8800)],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bar = tester.getRect(
      find.descendant(
        of: find.byKey(const ValueKey('yearly-bar-2026')),
        matching: find.byType(Container),
      ),
    );
    final card = tester.getRect(find.byType(YearlyPerformanceChart));

    expect(bar.width, lessThan(40));
    expect(bar.center.dx, closeTo(card.center.dx, 0.5));
  });

  testWidgets('bars keep the same width when another year appears', (
    tester,
  ) async {
    Rect paintedBar(WidgetTester tester, int year) => tester.getRect(
      find.descendant(
        of: find.byKey(ValueKey('yearly-bar-$year')),
        matching: find.byType(Container),
      ),
    );

    await tester.pumpWidget(
      _app(
        YearlyPerformanceChart(
          years: [_year(year: 2025, delta: 500, percent: 50, yearEnd: 1500)],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final loneWidth = paintedBar(tester, 2025).width;

    await tester.pumpWidget(
      _app(
        YearlyPerformanceChart(
          years: [
            _year(year: 2025, delta: 500, percent: 50, yearEnd: 1500),
            _year(year: 2026, delta: -300, percent: -20, yearEnd: 1200),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(paintedBar(tester, 2025).width, closeTo(loneWidth, 0.5));
  });

  testWidgets('the card survives the dashboard IntrinsicHeight row', (
    tester,
  ) async {
    // At desktop widths the dashboard places this chart inside an
    // IntrinsicHeight row. Any LayoutBuilder in the card that is asked for an
    // intrinsic height throws and takes the whole frame down, so this guards
    // the intrinsics contract rather than the visuals.
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.darkTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 1200,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: YearlyPerformanceChart(
                      years: [
                        _year(year: 2024, delta: 500, percent: 50, yearEnd: 1500),
                        _year(
                          year: 2025,
                          delta: -300,
                          percent: -20,
                          yearEnd: 1200,
                        ),
                        _year(year: 2026, delta: 800, percent: 30, yearEnd: 2000),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(child: SizedBox()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a one-sided year centres its baseline in the plot', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        YearlyPerformanceChart(
          years: [_year(year: 2026, delta: 1200, percent: 12, yearEnd: 8800)],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final plot = tester.getRect(find.byKey(const ValueKey('yearly-plot')));
    final baseline = tester.getRect(
      find.byKey(const ValueKey('yearly-baseline')),
    );

    expect(baseline.center.dy, closeTo(plot.center.dy, 1));
  });
}
