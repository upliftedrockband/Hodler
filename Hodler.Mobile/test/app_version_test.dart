import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/app_version.dart';
import 'package:package_info_plus/package_info_plus.dart';

class _VersionAdapter implements HttpClientAdapter {
  _VersionAdapter(this.body, {this.statusCode = 200});

  final String body;
  final int statusCode;
  final List<String> paths = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dioWith(_VersionAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://hodler.test'));
  dio.httpClientAdapter = adapter;
  return dio;
}

void _mockBuildVersion() {
  PackageInfo.setMockInitialValues(
    appName: 'Hodler',
    packageName: 'app.upliftedrockband.hodler',
    version: '1.0.0',
    buildNumber: '42',
    buildSignature: '',
  );
}

void main() {
  group('AppVersion.load', () {
    test('includes the build number in parentheses', () async {
      PackageInfo.setMockInitialValues(
        appName: 'Hodler',
        packageName: 'app.upliftedrockband.hodler',
        version: '1.0.0',
        buildNumber: '42',
        buildSignature: '',
      );

      expect(await AppVersion.load(), '1.0.0 (42)');
    });

    test('omits an unset build number', () async {
      PackageInfo.setMockInitialValues(
        appName: 'Hodler',
        packageName: 'app.upliftedrockband.hodler',
        version: '1.0.0',
        buildNumber: '0',
        buildSignature: '',
      );

      expect(await AppVersion.load(), '1.0.0');
    });

    test('returns null when the platform reports no version', () async {
      PackageInfo.setMockInitialValues(
        appName: 'Hodler',
        packageName: 'app.upliftedrockband.hodler',
        version: '',
        buildNumber: '',
        buildSignature: '',
      );

      expect(await AppVersion.load(), isNull);
    });
  });

  group('AppVersion.load from an API', () {
    test('reports the instance version instead of the build version', () async {
      _mockBuildVersion();
      final adapter = _VersionAdapter('{"version":"1.2.3"}');

      expect(await AppVersion.load(apiClient: _dioWith(adapter)), '1.2.3');
      expect(adapter.paths, [AppVersion.apiVersionPath]);
    });

    test('trims the reported version', () async {
      final adapter = _VersionAdapter('{"version":" 2.0.0 "}');

      expect(await AppVersion.load(apiClient: _dioWith(adapter)), '2.0.0');
    });

    test('falls back to the build version when the body has no version', () async {
      _mockBuildVersion();
      final adapter = _VersionAdapter('{}');

      expect(await AppVersion.load(apiClient: _dioWith(adapter)), '1.0.0 (42)');
    });

    test('falls back to the build version when the instance fails', () async {
      _mockBuildVersion();
      final adapter = _VersionAdapter('{"error":"boom"}', statusCode: 500);

      expect(await AppVersion.load(apiClient: _dioWith(adapter)), '1.0.0 (42)');
    });
  });
}
