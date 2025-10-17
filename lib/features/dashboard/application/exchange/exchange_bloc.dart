import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/environment.dart';
import 'package:identity_demo/features/dashboard/domain/exchange/exchange_dto.dart';
import 'package:identity_demo/features/dashboard/domain/exchange/exchange_data.dart';

import 'exchange_event.dart';
import 'exchange_state.dart';

class ExchangeBloc extends Bloc<ExchangeEvent, ExchangeState> {
  final Dio _dio;

  ExchangeBloc(this._dio) : super(const ExchangeInitial()) {
    on<LoadExchanges>(_onLoadExchanges);
    on<ConnectExchange>(_onConnectExchange);
    on<DisconnectExchange>(_onDisconnectExchange);
    on<SyncExchange>(_onSyncExchange);
  }

  Future<void> _onLoadExchanges(
    LoadExchanges event,
    Emitter<ExchangeState> emit,
  ) async {
    emit(ExchangesLoading());
    try {
      final response = await _dio.get(
        '${Environment.apiUrl}/api/Portfolio/connectedExchanges',
      );

      final exchanges = (response.data as List)
          .map((json) => ExchangeDto.fromJson(json))
          .toList();

      emit(ExchangesLoaded(exchanges));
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

      // First, save API key using UserSettings endpoint
      await _dio.post(
        '${Environment.apiUrl}/api/UserSettings/apiKey',
        data: {
          'apiKeyName': exchangeInfo?.name ?? 'Exchange',
          'apiKeyValue': event.apiKey,
          'secret': event.secret,
        },
      );

      // Then sync transactions
      await _dio.post(
        '${Environment.apiUrl}/api/Portfolio/sync/${event.cryptoExchangeId}',
      );

      emit(ExchangeConnected());
      add(const LoadExchanges());
    } catch (e) {
      emit(ExchangeError('Failed to connect exchange: ${e.toString()}'));
    }
  }

  Future<void> _onDisconnectExchange(
    DisconnectExchange event,
    Emitter<ExchangeState> emit,
  ) async {
    emit(ExchangesLoading());
    try {
      await _dio.delete(
        '${Environment.apiUrl}/api/Portfolio/exchange/${event.exchangeId}',
      );

      add(const LoadExchanges());
    } catch (e) {
      emit(ExchangeError('Failed to disconnect exchange: ${e.toString()}'));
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
        '${Environment.apiUrl}/api/Portfolio/sync/${event.exchangeId}',
      );

      // Restore the current exchanges list while syncing
      if (currentState is ExchangesLoaded) {
        emit(currentState);
      }
      add(const LoadExchanges());
    } catch (e) {
      if (currentState is ExchangesLoaded) {
        emit(currentState);
      }
      emit(ExchangeError('Failed to sync exchange: ${e.toString()}'));
    }
  }
}
