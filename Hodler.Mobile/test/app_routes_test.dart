import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/app_routes.dart';

void main() {
  group('AppRoutes.matchesLandingPath', () {
    test('matches the landing path with or without a trailing slash', () {
      expect(AppRoutes.matchesLandingPath('/home'), isTrue);
      expect(AppRoutes.matchesLandingPath('/home/'), isTrue);
    });

    test('matches the landing path below a deployment prefix', () {
      expect(AppRoutes.matchesLandingPath('/hodler/home'), isTrue);
    });

    test('does not match the app root or a lookalike path', () {
      expect(AppRoutes.matchesLandingPath('/'), isFalse);
      expect(AppRoutes.matchesLandingPath('/myhome'), isFalse);
      expect(AppRoutes.matchesLandingPath('/home/details'), isFalse);
    });
  });
}
