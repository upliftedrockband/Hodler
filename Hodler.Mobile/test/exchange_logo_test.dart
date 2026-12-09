import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/exchange/presentation/exchange_logo.dart';

Widget _wrap(Widget child, Brightness brightness) {
  return MaterialApp(
    theme: brightness == Brightness.dark
        ? AppThemes.darkTheme
        : AppThemes.lightTheme,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  // A decoration border insets a Container's child, which used to expose a
  // hairline of the white plate around every mark that carries a dark
  // background of its own.
  testWidgets('the mark fills its plate edge to edge', (tester) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        _wrap(
          const ExchangeLogo(
            logoPath: 'assets/images/exchanges/binance.png',
            name: 'Binance',
          ),
          brightness,
        ),
      );

      expect(
        tester.getSize(find.byType(Image)),
        tester.getSize(find.byType(ExchangeLogo)),
        reason: 'the mark is inset on the $brightness plate',
      );
    }
  });

  testWidgets('a mark without artwork falls back to its initials', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const ExchangeLogo(logoPath: '', name: 'Crypto.com'),
        Brightness.dark,
      ),
    );

    expect(find.byType(Image), findsNothing);
    expect(find.text('C'), findsOneWidget);
  });
}
