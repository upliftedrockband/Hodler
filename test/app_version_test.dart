import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/app_version.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  group('AppVersion.load', () {
    test('includes the build number in parentheses', () async {
      PackageInfo.setMockInitialValues(
        appName: 'Hodler',
        packageName: 'app.assemnabill.hodler',
        version: '1.0.0',
        buildNumber: '42',
        buildSignature: '',
      );

      expect(await AppVersion.load(), '1.0.0 (42)');
    });

    test('omits an unset build number', () async {
      PackageInfo.setMockInitialValues(
        appName: 'Hodler',
        packageName: 'app.assemnabill.hodler',
        version: '1.0.0',
        buildNumber: '0',
        buildSignature: '',
      );

      expect(await AppVersion.load(), '1.0.0');
    });

    test('returns null when the platform reports no version', () async {
      PackageInfo.setMockInitialValues(
        appName: 'Hodler',
        packageName: 'app.assemnabill.hodler',
        version: '',
        buildNumber: '',
        buildSignature: '',
      );

      expect(await AppVersion.load(), isNull);
    });
  });
}
