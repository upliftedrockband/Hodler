import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';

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
  group('MetricsGrid', () {
    // Counts that are not multiples of the configured column counts exercise
    // the partial last row (e.g. 5 metrics in 2/3 columns used to throw a
    // RangeError when the tax-free metric was hidden).
    for (final count in [1, 5, 6, 7]) {
      for (final width in [400.0, 800.0]) {
        testWidgets('renders $count metrics at width $width', (tester) async {
          await _pumpGrid(tester, count, width);

          expect(tester.takeException(), isNull);
          expect(find.text('Label 0'.toUpperCase()), findsOneWidget);
          expect(
            find.text('Label ${count - 1}'.toUpperCase()),
            findsOneWidget,
          );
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
    });

    testWidgets('partial last row distributes across the available width',
        (tester) async {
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
  });
}
