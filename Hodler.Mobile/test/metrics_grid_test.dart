import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';

/// Loads the bundled Inter faces so width-sensitive assertions run against the
/// metrics the app actually renders instead of the default test font, whose
/// every glyph is a full em square.
Future<void> _loadInter() async {
  final loader = FontLoader('Inter')
    ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'));
  await loader.load();
}

List<MetricEntry> _metrics(int count) => [
  for (var i = 0; i < count; i++) MetricEntry('Label $i', 'Value $i'),
];

Future<void> _pumpGrid(WidgetTester tester, int count, double width) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: MetricsGrid(metrics: _metrics(count)),
          ),
        ),
      ),
    ),
  );
}

Finder _tileOf(int index) => find
    .ancestor(
      of: find.text('Label $index'.toUpperCase()),
      matching: find.byType(Material),
    )
    .first;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MetricsGrid', () {
    setUpAll(_loadInter);

    // Counts that are not multiples of the configured column counts exercise
    // the partial last row (e.g. 5 metrics in 2/3 columns used to throw a
    // RangeError when the tax-free metric was hidden).
    for (final count in [1, 5, 6, 7]) {
      for (final width in [400.0, 800.0]) {
        testWidgets('renders $count metrics at width $width', (tester) async {
          await _pumpGrid(tester, count, width);

          expect(tester.takeException(), isNull);
          expect(find.text('Label 0'.toUpperCase()), findsOneWidget);
          expect(find.text('Label ${count - 1}'.toUpperCase()), findsOneWidget);
        });
      }
    }

    testWidgets(
      'last row with one metric spans the full width instead of leaving an empty cell',
      (tester) async {
        // Width 400 => 2 columns. 5 metrics => 2 + 2 + 1.
        await _pumpGrid(tester, 5, 400);

        final firstTile = tester.getSize(_tileOf(0));
        final lastTile = tester.getSize(_tileOf(4));

        // The last row contains only the 5th metric, expanded across both columns.
        expect(lastTile.width, closeTo(398, 2));
        expect(lastTile.width, greaterThan(firstTile.width * 1.9));
      },
    );

    testWidgets('partial last row distributes across the available width', (
      tester,
    ) async {
      // Width 800 => 3 columns. 5 metrics => 3 + 2.
      await _pumpGrid(tester, 5, 800);

      final firstTile = tester.getSize(_tileOf(0));
      final fourthTile = tester.getSize(_tileOf(3));
      final fifthTile = tester.getSize(_tileOf(4));

      // Full rows keep 3 columns; the last row has 2 tiles sharing the width.
      expect(firstTile.width, closeTo(798 / 3, 2));
      expect(fourthTile.width, closeTo(798 / 2, 2));
      expect(fifthTile.width, closeTo(798 / 2, 2));
    });

    testWidgets('renders the value suffix beside the amount in its colour', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              child: MetricsGrid(
                columnsForWidth: (_) => 1,
                metrics: const [
                  MetricEntry(
                    'Total P/L',
                    '€87,199.45',
                    valueSuffix: '4,124.92%',
                    color: Colors.green,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final amount = find.text('€87,199.45');
      final suffix = find.text('(4,124.92%)');
      expect(amount, findsOneWidget);
      expect(suffix, findsOneWidget);

      // One row: the percentage starts to the right of the amount and the two
      // share a line instead of being stacked.
      expect(
        tester.getTopLeft(suffix).dx,
        greaterThanOrEqualTo(tester.getTopRight(amount).dx),
      );
      expect(
        tester.getTopLeft(suffix).dy,
        lessThan(tester.getBottomLeft(amount).dy),
      );

      // Both figures share the amount's colour rather than the muted variant.
      final amountColor = tester.widget<Text>(amount).style!.color;
      final suffixColor = tester.widget<Text>(suffix).style!.color;
      expect(amountColor, Colors.green);
      expect(suffixColor, amountColor);
    });

    testWidgets('a wide dashboard tile keeps the return beside its amount', (
      tester,
    ) async {
      // 1440dp gives the default six columns ~208dp of content per tile; the
      // percentage sits on the amount's line there.
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Inter'),
          home: Scaffold(
            body: SizedBox(
              width: 1440,
              child: MetricsGrid(
                metrics: const [
                  MetricEntry(
                    'Total P/L',
                    r'-$17,325.18',
                    valueSuffix: '-18.78%',
                    color: Colors.red,
                  ),
                  MetricEntry('Total Bitcoin', '₿0.2481'),
                  MetricEntry('BTC Price', r'$69,841.20'),
                  MetricEntry('Avg BTC Price', r'$74,092.11'),
                  MetricEntry('Net Invested', r'$104,534.37'),
                  MetricEntry('Tax-Free Amount', r'$12,004.00'),
                ],
              ),
            ),
          ),
        ),
      );

      final amount = find.text(r'-$17,325.18');
      final suffix = find.text('(-18.78%)');
      expect(amount, findsOneWidget);
      expect(suffix, findsOneWidget);
      expect(
        tester.getTopLeft(suffix).dx,
        greaterThanOrEqualTo(tester.getTopRight(amount).dx),
      );
      expect(
        tester.getTopLeft(suffix).dy,
        lessThan(tester.getBottomLeft(amount).dy),
      );
    });

    testWidgets(
      'long value plus suffix wraps instead of overflowing at 360dp',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 360,
                child: MetricsGrid(
                  metrics: const [
                    MetricEntry(
                      'Tax-Free Gain',
                      '€289,199.45',
                      valueSuffix: '4,124.92%',
                    ),
                    MetricEntry('Net Invested', '€1,234,567.89'),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('€289,199.45'), findsOneWidget);
        expect(find.text('(4,124.92%)'), findsOneWidget);

        // No room for both on one line at 360dp: the percentage wraps onto the
        // next line whole rather than being truncated.
        final amount = find.text('€289,199.45');
        final suffix = find.text('(4,124.92%)');
        expect(
          tester.getTopLeft(suffix).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(amount).dy),
        );
        final tile = tester.getRect(
          find
              .ancestor(
                of: find.text('TAX-FREE GAIN'),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(tester.getRect(suffix).right, lessThanOrEqualTo(tile.right));
      },
    );
  });
}
