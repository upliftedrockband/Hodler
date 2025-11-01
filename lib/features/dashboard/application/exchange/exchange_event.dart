import 'package:identity_demo/features/dashboard/domain/exchange/crypto_exchange_names.dart';

abstract class ExchangeEvent {
  const ExchangeEvent();
}

class LoadExchanges extends ExchangeEvent {
  const LoadExchanges();
}

class ConnectExchange extends ExchangeEvent {
  final CryptoExchangeId cryptoExchangeId;
  final String apiKey;
  final String? secret;

  const ConnectExchange({
    required this.cryptoExchangeId,
    required this.apiKey,
    this.secret,
  });
}

class DisconnectExchange extends ExchangeEvent {
  final CryptoExchangeId exchangeId;
  final bool removeTransactions;

  const DisconnectExchange(this.exchangeId, this.removeTransactions);
}

class SyncExchange extends ExchangeEvent {
  final CryptoExchangeId exchangeId;

  const SyncExchange(this.exchangeId);
}
