import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:hodler/features/dashboard/data/portfolio_cache_service.dart';
import 'package:hodler/features/exchange/domain/exchange_data.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';

import 'exchange_event.dart';
import 'exchange_state.dart';

class ExchangeBloc extends Bloc<ExchangeEvent, ExchangeState> {
  /// Connecting or syncing an exchange imports its complete trade history and
  /// can legitimately take minutes (Kraken pages its ledger and the backend
  /// then re-values every trade). The app-wide 30 s timeout aborts the request
  /// before the server can answer, which Dio reports as a connection timeout.
  /// This longer timeout is scoped to the exchange endpoints only.
  static const Duration exchangeOperationTimeout = Duration(minutes: 5);

  final Dio _dio;
  final PortfolioBloc _portfolioBloc;
  final PortfolioCacheService? _cacheService;

  ExchangeBloc(this._dio, this._portfolioBloc, [this._cacheService])
    : super(const ExchangeInitial()) {
    on<RestoreCachedExchanges>(_onRestoreCachedExchanges);
    on<LoadExchanges>(_onLoadExchanges);
    on<ConnectExchange>(_onConnectExchange);
    on<DisconnectExchange>(_onDisconnectExchange);
    on<SyncExchange>(_onSyncExchange);
  }

  Future<void> _onRestoreCachedExchanges(
    RestoreCachedExchanges event,
    Emitter<ExchangeState> emit,
  ) async {
    final exchanges = await _cacheService?.getExchanges();
    if (exchanges == null || isClosed) return;
    emit(ExchangesLoaded(exchanges));
  }

  Future<void> _onLoadExchanges(
    LoadExchanges event,
    Emitter<ExchangeState> emit,
  ) async {
    emit(ExchangesLoading());
    try {
      final response = await _dio.get('/api/Portfolio/connectedExchanges');
      final exchanges = (response.data as List)
          .map((json) => ExchangeDto.fromJson(json))
          .toList();
      emit(ExchangesLoaded(exchanges));
      unawaited(_cacheService?.saveExchanges(exchanges));
    } catch (e) {
      emit(ExchangeError("Failed to retrieve connected exchanges"));
    }
  }

  Future<void> _onConnectExchange(
    ConnectExchange event,
    Emitter<ExchangeState> emit,
  ) async {
    emit(ExchangeConnecting());
    try {
      final exchangeInfo = ExchangeData.getExchangeById(event.cryptoExchangeId);
      await _dio.post(
        '/api/UserSettings/apiKey',
        data: {
          'apiKeyName': exchangeInfo?.name ?? 'Exchange',
          'apiKeyValue': event.apiKey,
          'secret': event.secret,
          'passphrase': event.passphrase,
        },
        options: _exchangeOperationOptions(),
      );
      await _dio.post(
        '/api/Portfolio/sync/${event.cryptoExchangeId.index}',
        options: _exchangeOperationOptions(),
      );
      emit(ExchangeConnected());
      reloadPortfolio();
    } catch (e) {
      emit(ExchangeError('Failed to connect application: ${e.toString()}'));
    }
  }

  Future<void> _onDisconnectExchange(
    DisconnectExchange event,
    Emitter<ExchangeState> emit,
  ) async {
    emit(ExchangesLoading());
    try {
      await _dio.delete(
        '/api/Portfolio/exchange/${event.exchangeId.index}',
        queryParameters: {'removeTransactions': event.removeTransactions},
        options: _exchangeOperationOptions(),
      );

      reloadPortfolio();
    } catch (e) {
      emit(ExchangeError('Failed to disconnect application: ${e.toString()}'));
    }
  }

  Future<void> _onSyncExchange(
    SyncExchange event,
    Emitter<ExchangeState> emit,
  ) async {
    final currentState = state;
    emit(ExchangeSyncing());
    try {
      await _dio.post(
        '/api/Portfolio/sync/${event.exchangeId.index}',
        options: _exchangeOperationOptions(),
      );
      reloadPortfolio();
    } catch (e) {
      if (currentState is ExchangesLoaded) {
        emit(currentState);
      }
      emit(ExchangeError('Failed to sync application: ${e.toString()}'));
    }
  }

  void reloadPortfolio() {
    add(const LoadExchanges());
    _portfolioBloc.add(const LoadPortfolioChart());
    _portfolioBloc.add(const LoadPortfolioSummary());
  }

  Options _exchangeOperationOptions() => Options(
    connectTimeout: exchangeOperationTimeout,
    receiveTimeout: exchangeOperationTimeout,
  );
}
