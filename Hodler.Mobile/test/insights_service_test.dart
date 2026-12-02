import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/features/insights/data/insights_service.dart';
import 'package:hodler/features/transactions/data/transaction_service.dart';

class _JsonAdapter implements HttpClientAdapter {
  final String body;
  final int status;

  RequestOptions? lastRequest;

  _JsonAdapter(this.body, {this.status = 200});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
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

InsightsService _serviceWith(_JsonAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return InsightsService(TransactionService(dio), dio);
}

void main() {
  test('priceHistory reads a window of closes oldest first', () async {
    final adapter = _JsonAdapter('''
      [
        {"date": "2026-12-02", "price": {"amount": 55000, "fiatCurrency": 3}},
        {"date": "2026-11-30", "price": {"amount": 54000, "fiatCurrency": 3}},
        {"date": "2026-12-01", "price": {"amount": 54500, "fiatCurrency": 3}}
      ]
    ''');
    final history = await _serviceWith(adapter).priceHistory(
      from: DateTime(2026, 11, 30),
      to: DateTime(2026, 12, 2),
      currency: FiatCurrency.euro,
    );

    expect(
      history.map((point) => point.price),
      orderedEquals([54000, 54500, 55000]),
    );
    expect(history.first.date, DateTime(2026, 11, 30));
    expect(history.last.date, DateTime(2026, 12, 2));
  });

  test(
    'priceHistory asks for the window in ISO days and the currency',
    () async {
      final adapter = _JsonAdapter('[]');
      await _serviceWith(adapter).priceHistory(
        from: DateTime(2025, 12, 2),
        to: DateTime(2026, 12, 2),
        currency: FiatCurrency.euro,
      );

      expect(adapter.lastRequest?.path, '/api/Portfolio/bitcoinPriceHistory');
      expect(adapter.lastRequest?.queryParameters, {
        'from': '2025-12-02',
        'to': '2026-12-02',
        'currency': FiatCurrency.euro.value,
      });
    },
  );

  test(
    'priceHistory drops a point that cannot be placed on the chart',
    () async {
      final adapter = _JsonAdapter('''
      [
        {"date": "2026-12-01", "price": {"amount": 54500, "fiatCurrency": 3}},
        {"date": "not-a-day", "price": {"amount": 54000, "fiatCurrency": 3}},
        {"date": "2026-11-30", "price": {"amount": 0, "fiatCurrency": 3}},
        {"date": "2026-11-29"}
      ]
    ''');
      final history = await _serviceWith(adapter).priceHistory(
        from: DateTime(2026, 11, 29),
        to: DateTime(2026, 12, 1),
        currency: FiatCurrency.euro,
      );

      expect(history.map((point) => point.price), orderedEquals([54500]));
    },
  );

  test('priceHistory is empty when the instance fails the request', () async {
    final history = await _serviceWith(_JsonAdapter('', status: 500))
        .priceHistory(
          from: DateTime(2026, 11, 29),
          to: DateTime(2026, 12, 1),
          currency: FiatCurrency.euro,
        );

    expect(history, isEmpty);
  });
}
