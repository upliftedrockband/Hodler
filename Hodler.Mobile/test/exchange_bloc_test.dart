import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/data/portfolio_service.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_event.dart';
import 'package:hodler/features/exchange/application/exchange_state.dart';
import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final isDelete = options.method == 'DELETE';
    return ResponseBody.fromString(
      isDelete ? '' : jsonEncode(const []),
      isDelete ? 204 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('disconnecting an exchange calls the disconnect endpoint', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    final portfolioBloc = PortfolioBloc(PortfolioService(dio));
    final bloc = ExchangeBloc(dio, portfolioBloc);
    addTearDown(bloc.close);
    addTearDown(portfolioBloc.close);

    final loaded = bloc.stream.firstWhere((state) => state is ExchangesLoaded);
    bloc.add(const DisconnectExchange(CryptoExchangeId.kraken, true));
    await loaded;

    final disconnect = adapter.requests.firstWhere(
      (request) => request.method == 'DELETE',
    );
    expect(disconnect.path, '/api/Portfolio/exchange/2');
    expect(disconnect.queryParameters['removeTransactions'], isTrue);
  });
}
