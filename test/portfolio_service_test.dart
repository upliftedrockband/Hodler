import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/dashboard/data/portfolio_service.dart';

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.statuses);

  final List<int> statuses;
  final List<Map<String, dynamic>> payloads = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    payloads.add(Map<String, dynamic>.from(options.data as Map));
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
  test('connectWallet sends every WalletConnect address', () async {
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
}
