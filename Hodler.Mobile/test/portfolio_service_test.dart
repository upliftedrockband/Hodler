import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/dashboard/data/portfolio_service.dart';
import 'package:hodler/core/utils/wallet_icons.dart';

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.statuses);

  final List<int> statuses;
  final List<Map<String, dynamic>> payloads = [];
  final List<String> paths = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    payloads.add(
      options.data is Map
          ? Map<String, dynamic>.from(options.data as Map)
          : <String, dynamic>{},
    );
    paths.add(options.path);
    final status = statuses[payloads.length - 1];
    return ResponseBody.fromString(
      status == 200 ? '' : '{"error":"invalid payload"}',
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

PortfolioService _serviceWith(_RecordingAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return PortfolioService(dio);
}

void main() {
  test('connectWallet sends every imported address', () async {
    final adapter = _RecordingAdapter([200]);
    final service = _serviceWith(adapter);

    final result = await service.connectWallet(
      addresses: ['bc1qfirst', 'bc1qchange'],
      name: 'Xverse',
      emoji: '0',
      color: '#2E1065',
    );

    expect(result.isLeft(), isTrue);
    expect(adapter.payloads.single['addresses'], ['bc1qfirst', 'bc1qchange']);
    expect(adapter.payloads.single.containsKey('address'), isFalse);
  });

  test('connectWallet sends the primary address for manual entry', () async {
    final adapter = _RecordingAdapter([200]);
    final service = _serviceWith(adapter);

    await service.connectWallet(
      addresses: ['bc1qfirst'],
      name: 'Pasted',
      emoji: '0',
      color: '#2E1065',
    );

    expect(adapter.payloads.single['addresses'], ['bc1qfirst']);
    expect(adapter.payloads.single.containsKey('address'), isFalse);
  });

  test(
    'connectWallet rejects an empty address set before calling the API',
    () async {
      final adapter = _RecordingAdapter([200]);
      final service = _serviceWith(adapter);

      final result = await service.connectWallet(
        addresses: const [],
        name: 'Empty',
        emoji: '0',
        color: '#2E1065',
      );

      expect(result.isRight(), isTrue);
      expect(adapter.payloads, isEmpty);
    },
  );

  test('connectWallet reports a failed request', () async {
    final adapter = _RecordingAdapter([400]);
    final service = _serviceWith(adapter);

    final result = await service.connectWallet(
      addresses: ['bc1qfirst'],
      name: 'Xverse',
      emoji: '0',
      color: '#2E1065',
    );

    expect(result.isRight(), isTrue);
    expect(adapter.payloads, hasLength(1));
  });

  test(
    'connectWallet sends a branded avatar to an up-to-date server',
    () async {
      final adapter = _RecordingAdapter([200]);
      final service = _serviceWith(adapter);

      final result = await service.connectWallet(
        addresses: ['bc1qfirst'],
        name: 'BitBox Wallet',
        emoji: 'brand:bitbox',
        color: '#2E1065',
      );

      expect(result.isLeft(), isTrue);
      expect(adapter.payloads, hasLength(1));
      expect(adapter.payloads.single['icon'], 'brand:bitbox');
    },
  );

  test(
    'connectWallet sends the brand even when a custom avatar is chosen',
    () async {
      final adapter = _RecordingAdapter([200]);
      final service = _serviceWith(adapter);

      final result = await service.connectWallet(
        addresses: ['bc1qfirst'],
        name: 'BitBox Wallet',
        emoji: '2',
        color: '#2E1065',
        brand: 'brand:bitbox',
      );

      expect(result.isLeft(), isTrue);
      expect(adapter.payloads.single['icon'], '2');
      expect(adapter.payloads.single['brand'], 'brand:bitbox');
    },
  );

  test('connectWallet omits the brand for manual entry', () async {
    final adapter = _RecordingAdapter([200]);
    final service = _serviceWith(adapter);

    await service.connectWallet(
      addresses: ['bc1qfirst'],
      name: 'Pasted',
      emoji: '0',
      color: '#2E1065',
    );

    expect(adapter.payloads.single.containsKey('brand'), isFalse);
  });

  test(
    'connectWallet downgrades a rejected brand avatar instead of failing',
    () async {
      // Older servers reject multi-character icons with a 400.
      final adapter = _RecordingAdapter([400, 200]);
      final service = _serviceWith(adapter);

      final result = await service.connectWallet(
        addresses: ['bc1qfirst'],
        name: 'BitBox Wallet',
        emoji: 'brand:bitbox',
        color: '#2E1065',
      );

      expect(result.isLeft(), isTrue);
      expect(adapter.payloads, hasLength(2));
      expect(adapter.payloads.first['icon'], 'brand:bitbox');
      expect(adapter.payloads.last['icon'], WalletIcons.defaultCodePoint);
      expect(adapter.payloads.last['addresses'], ['bc1qfirst']);
    },
  );

  test('retryWalletSync posts to the wallet sync endpoint', () async {
    final adapter = _RecordingAdapter([202]);
    final service = _serviceWith(adapter);

    final result = await service.retryWalletSync('wallet-123');

    expect(result.isLeft(), isTrue);
    expect(adapter.paths.single, '/api/Portfolio/Wallets/wallet-123/sync');
  });

  test('retryWalletSync reports a failed request', () async {
    final adapter = _RecordingAdapter([429]);
    final service = _serviceWith(adapter);

    final result = await service.retryWalletSync('wallet-123');

    expect(result.isRight(), isTrue);
  });
}
