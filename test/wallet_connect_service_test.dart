import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/wallets/data/wallet_connect_service.dart';
import 'package:reown_core/reown_core.dart';

class _ConfigurationAdapter implements HttpClientAdapter {
  _ConfigurationAdapter(this.status, this.body);

  final int status;
  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

WalletConnectService _serviceWithAdapter(
  HttpClientAdapter adapter, {
  String projectId = '',
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return WalletConnectService(projectId: projectId, dio: dio);
}

void main() {
  group('WalletConnectService configuration', () {
    test('is not configured without a project id', () {
      final service = WalletConnectService(projectId: '');
      expect(service.isConfigured, isFalse);
    });

    test('rejects project ids with unexpected characters', () {
      final service = WalletConnectService(projectId: 'bad project id!');
      expect(service.isConfigured, isFalse);
    });

    test(
      'createConnection reports notConfigured instead of hitting the relay',
      () async {
        final service = WalletConnectService(projectId: '');

        await expectLater(
          service.createConnection(),
          throwsA(
            isA<WalletConnectException>().having(
              (error) => error.failure,
              'failure',
              WalletConnectFailure.notConfigured,
            ),
          ),
        );
      },
    );
  });

  group('WalletConnectService runtime configuration', () {
    test('uses the project id and relay exposed by the server', () async {
      final service = _serviceWithAdapter(
        _ConfigurationAdapter(
          200,
          '{"projectId":"runtime-project","relayUrl":"wss://relay.example.test"}',
        ),
      );

      expect(service.isConfigured, isFalse);

      await service.ensureConfiguration();

      expect(service.isConfigured, isTrue);
      expect(service.projectId, 'runtime-project');
      expect(service.relayUrl, 'wss://relay.example.test');
    });

    test(
      'keeps compile-time configuration when the endpoint is missing',
      () async {
        final service = _serviceWithAdapter(
          _ConfigurationAdapter(404, ''),
          projectId: 'compile-time-project',
        );

        await service.ensureConfiguration();

        expect(service.isConfigured, isTrue);
        expect(service.projectId, 'compile-time-project');
      },
    );

    test('ignores an insecure relay URL from the server', () async {
      final service = _serviceWithAdapter(
        _ConfigurationAdapter(
          200,
          '{"projectId":"runtime-project","relayUrl":"http://relay.example.test"}',
        ),
      );

      await service.ensureConfiguration();

      expect(service.relayUrl, ReownConstants.DEFAULT_RELAY_URL);
    });

    test('ignores an invalid project id from the server', () async {
      final service = _serviceWithAdapter(
        _ConfigurationAdapter(
          200,
          '{"projectId":"bad project id!","relayUrl":"wss://relay.example.test"}',
        ),
      );

      await service.ensureConfiguration();

      expect(service.isConfigured, isFalse);
      expect(service.projectId, isEmpty);
    });

    test('accepts a loopback ws relay but rejects a remote ws relay', () async {
      final local = WalletConnectService(
        projectId: 'project-id',
        relayUrl: 'ws://localhost:8080',
      );
      final remote = WalletConnectService(
        projectId: 'project-id',
        relayUrl: 'ws://relay.example.test',
      );

      expect(local.relayUrl, 'ws://localhost:8080');
      expect(remote.relayUrl, ReownConstants.DEFAULT_RELAY_URL);
    });
  });

  group('WalletConnectService.parseAddresses', () {
    test('reads getAccountAddresses JSON strings', () {
      expect(
        WalletConnectService.parseAddresses(
          '[{"address":"bc1qfirst","path":"m/84\'/0\'/0\'/0/0"},'
          '{"address":"bc1qchange","path":"m/84\'/0\'/0\'/1/0"}]',
        ),
        ['bc1qfirst', 'bc1qchange'],
      );
    });

    test('reads list results and trims duplicates', () {
      expect(
        WalletConnectService.parseAddresses([
          'bc1qfirst',
          ' bc1qfirst ',
          'bc1qsecond',
          '',
        ]),
        ['bc1qfirst', 'bc1qsecond'],
      );
    });

    test('reads objects with an addresses key', () {
      expect(
        WalletConnectService.parseAddresses({
          'addresses': ['bc1qfirst', 'bc1qsecond'],
        }),
        ['bc1qfirst', 'bc1qsecond'],
      );
    });

    test('reads a single address object', () {
      expect(WalletConnectService.parseAddresses({'address': 'bc1qfirst'}), [
        'bc1qfirst',
      ]);
    });

    test('returns an empty list for malformed input', () {
      expect(WalletConnectService.parseAddresses('not json'), isEmpty);
      expect(WalletConnectService.parseAddresses(null), isEmpty);
    });
  });
}
