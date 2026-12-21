import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/insights/data/insights_service.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_market_layout.dart';
import 'package:hodler/features/transactions/data/transaction_service.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.response);

  final ResponseBody Function() response;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return response();
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object data, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(data),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

InsightsService _serviceWith(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return InsightsService(TransactionService(dio), dio);
}

Widget _layout(bool feedsEnabled) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(
      child: InsightsMarketLayout(
        feedsEnabled: feedsEnabled,
        marketCard: const Text('market'),
        sentimentCard: const Text('fear and greed'),
        newsCard: const Text('news'),
      ),
    ),
  ),
);

void main() {
  group('InsightsService.marketFeedsEnabled', () {
    test('reads a disabled flag', () async {
      final adapter = _Adapter(() => _json({'enabled': false}));

      expect(await _serviceWith(adapter).marketFeedsEnabled(), isFalse);
      expect(adapter.requests.single.path, '/api/Market/feeds');
    });

    test('reads an enabled flag', () async {
      final adapter = _Adapter(() => _json({'enabled': true}));

      expect(await _serviceWith(adapter).marketFeedsEnabled(), isTrue);
    });

    test('keeps the cards when the route fails', () async {
      final adapter = _Adapter(() => _json('missing', status: 404));

      expect(await _serviceWith(adapter).marketFeedsEnabled(), isTrue);
    });

    test('keeps the cards for an unexpected payload', () async {
      final adapter = _Adapter(() => _json({'enabled': 'no'}));

      expect(await _serviceWith(adapter).marketFeedsEnabled(), isTrue);
    });
  });

  group('InsightsMarketLayout', () {
    testWidgets('shows the sentiment and news cards while feeds are on', (
      tester,
    ) async {
      await tester.pumpWidget(_layout(true));

      expect(find.text('market'), findsOneWidget);
      expect(find.text('fear and greed'), findsOneWidget);
      expect(find.text('news'), findsOneWidget);
    });

    testWidgets('leaves both cards out when feeds are off', (tester) async {
      await tester.pumpWidget(_layout(false));

      expect(find.text('market'), findsOneWidget);
      expect(find.text('fear and greed'), findsNothing);
      expect(find.text('news'), findsNothing);
    });
  });
}
