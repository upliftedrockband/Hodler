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

    if (options.method == 'DELETE') {
      return ResponseBody.fromString('', 204, headers: _jsonHeaders());
    }

    if (options.path.contains('/valueChart')) {
      return _json({
        'spots': const [],
        'portfolioValueInFiat': _fiatAmount,
        'fiatReturnOnInvestmentPercentage': 0,
        'yearlyPerformance': const [],
      });
    }

    if (options.path.contains('/summary')) {
      return _json({
        'fiatNetInvested': _fiatAmount,
        'totalBitcoin': 0,
        'currentBitcoinPrice': _fiatAmount,
        'portfolioValue': _fiatAmount,
        'fiatReturnOnInvestment': _fiatAmount,
        'fiatReturnOnInvestmentPercentage': 0,
        'averageBitcoinPrice': _fiatAmount,
        'taxFreeFiatAmount': _fiatAmount,
        'taxFreeFiatAmountPercentage': 0,
      });
    }

    if (options.path.contains('/connectedExchanges')) {
      return _json(const []);
    }

    return _json(const {});
  }

  @override
  void close({bool force = false}) {}

  static const _fiatAmount = {'amount': 0, 'fiatCurrency': 1};

  static Map<String, List<String>> _jsonHeaders() => {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  };

  static ResponseBody _json(Object data) =>
      ResponseBody.fromString(jsonEncode(data), 200, headers: _jsonHeaders());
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

  test('connecting a passphrase exchange sends the third credential', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    final portfolioBloc = PortfolioBloc(PortfolioService(dio));
    final bloc = ExchangeBloc(dio, portfolioBloc);
    addTearDown(bloc.close);
    addTearDown(portfolioBloc.close);

    final connected = bloc.stream.firstWhere((state) => state is ExchangeConnected);
    bloc.add(
      const ConnectExchange(
        cryptoExchangeId: CryptoExchangeId.kucoin,
        apiKey: 'key',
        secret: 'secret',
        passphrase: 'memo',
      ),
    );
    await connected;

    final connect = adapter.requests.firstWhere(
      (request) => request.path == '/api/UserSettings/apiKey',
    );
    final body = connect.data as Map<String, dynamic>;
    expect(body['apiKeyName'], 'Kucoin');
    expect(body['apiKeyValue'], 'key');
    expect(body['secret'], 'secret');
    expect(body['passphrase'], 'memo');
  });

  test('syncing an exchange uses the extended exchange timeout', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://example.test',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    )..httpClientAdapter = adapter;
    final portfolioBloc = PortfolioBloc(PortfolioService(dio));
    final bloc = ExchangeBloc(dio, portfolioBloc);
    addTearDown(bloc.close);
    addTearDown(portfolioBloc.close);

    final reloaded = bloc.stream.firstWhere(
      (state) => state is ExchangesLoaded,
    );
    bloc.add(const SyncExchange(CryptoExchangeId.kraken));
    await reloaded;

    final sync = adapter.requests.firstWhere(
      (request) => request.path == '/api/Portfolio/sync/2',
    );
    expect(sync.method, 'POST');
    expect(sync.connectTimeout, ExchangeBloc.exchangeOperationTimeout);
    expect(sync.receiveTimeout, ExchangeBloc.exchangeOperationTimeout);
  });
}
