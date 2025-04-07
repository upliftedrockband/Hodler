import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/dashboard/domain/exchange/exchange_dto.dart';

import 'exchange_event.dart';
import 'exchange_state.dart';

class ExchangeBloc extends Bloc<ExchangeEvent, ExchangeState> {
  final Dio _dio;

  ExchangeBloc(this._dio) : super(ExchangeInitial()) {
    on<LoadExchanges>(_onLoadExchanges);
    on<AddExchange>(_onAddExchange);
    on<RemoveExchange>(_onRemoveExchange);
  }

  Future<void> _onLoadExchanges(
    LoadExchanges event,
    Emitter<ExchangeState> emit,
  ) async {
    emit(ExchangeLoading());
    try {
      // todo: implement end point
      final response = await _dio.get('/connectedExchanges');
      final exchanges = (response.data['exchange'] as List)
          .map((json) => ExchangeDto.fromJson(json))
          .toList();
      emit(ExchangesLoaded(exchanges));
    } catch (e) {
      emit(ExchangeError(e.toString()));
    }
  }

  Future<void> _onAddExchange(
    AddExchange event,
    Emitter<ExchangeState> emit,
  ) async {
    try {
      if (event.isApiKeyBased) {
        await _dio.post(
          '/usersettings/apiKey',
          data: {
            'ApiKeyName': event.exchangeName,
            'ApiKeyValue': event.apiKey,
            'Secret': event.secret,
          },
        );
      }
      add(LoadExchanges());
    } catch (e) {
      emit(ExchangeError(e.toString()));
    }
  }

  Future<void> _onRemoveExchange(
    RemoveExchange event,
    Emitter<ExchangeState> emit,
  ) async {
    try {
      await _dio.delete('/portfolio/exchange/${event.exchangeId}');
      add(LoadExchanges());
    } catch (e) {
      emit(ExchangeError(e.toString()));
    }
  }
}
