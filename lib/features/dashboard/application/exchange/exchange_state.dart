import 'package:identity_demo/features/dashboard/domain/exchange/exchange_dto.dart';

abstract class ExchangeState {
  const ExchangeState();
}

class ExchangeInitial extends ExchangeState {
  const ExchangeInitial();
}

class ExchangesLoading extends ExchangeState {}

class ExchangesLoaded extends ExchangeState {
  final List<ExchangeDto> exchanges;

  const ExchangesLoaded(this.exchanges);
}

class ExchangeError extends ExchangeState {
  final String message;

  const ExchangeError(this.message);
}

class ExchangeConnecting extends ExchangeState {}

class ExchangeConnected extends ExchangeState {}

class ExchangeSyncing extends ExchangeState {}
