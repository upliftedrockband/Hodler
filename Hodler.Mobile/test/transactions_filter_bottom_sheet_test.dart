import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/presentation/transactions_filter_bottom_sheet.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Loads the bundled Inter faces so width-sensitive assertions run against the
/// metrics the app actually renders instead of the default test font.
Future<void> _loadInter() async {
  final loader = FontLoader('Inter')
    ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'));
  await loader.load();
}

Widget _app({required double width, Locale? locale}) => MaterialApp(
  theme: AppThemes.darkTheme,
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: width,
        child: TransactionsFilterBottomSheet(
          currentFilter: TransactionFilter.empty,
          onFilterApplied: (_) {},
          onFilterReset: () {},
        ),
      ),
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadInter);

  group('TransactionsFilterBottomSheet range headers', () {
    // 393.3 is the phone width that used to overflow by 6px: the sheet's 16px
    // padding leaves 361.3 for the label/value row.
    for (final width in [393.3, 360.0, 320.0]) {
      testWidgets('fits the range header at width $width', (tester) async {
        await tester.pumpWidget(_app(width: width));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }

    // German labels are longer than the English ones that originally broke.
    testWidgets('fits the range header in German', (tester) async {
      await tester.pumpWidget(_app(width: 393.3, locale: const Locale('de')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Bitcoin-Betragsbereich'), findsOneWidget);
    });

    // Arabic mirrors the row; both children must still fit.
    testWidgets('fits the range header in Arabic (RTL)', (tester) async {
      await tester.pumpWidget(_app(width: 393.3, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('نطاق مبلغ البيتكوين'), findsOneWidget);
    });
  });
}
