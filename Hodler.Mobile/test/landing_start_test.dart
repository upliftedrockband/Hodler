import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/landing_start.dart';

void main() {
  group('shouldStartOnLanding', () {
    test('native builds always start in setup', () {
      expect(
        shouldStartOnLanding(
          isWeb: false,
          onLandingRoute: false,
          appRequested: false,
        ),
        isFalse,
      );
    });

    test('web starts on the landing page when no app entry is requested', () {
      expect(
        shouldStartOnLanding(
          isWeb: true,
          onLandingRoute: false,
          appRequested: false,
        ),
        isTrue,
      );
    });

    test('the explicit app entry skips the landing page', () {
      expect(
        shouldStartOnLanding(
          isWeb: true,
          onLandingRoute: false,
          appRequested: true,
        ),
        isFalse,
      );
    });

    test('/home opens the landing page even with the app marker', () {
      expect(
        shouldStartOnLanding(
          isWeb: true,
          onLandingRoute: true,
          appRequested: true,
        ),
        isTrue,
      );
    });
  });
}
