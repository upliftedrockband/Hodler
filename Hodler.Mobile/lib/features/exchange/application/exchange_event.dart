import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';

abstract class ExchangeEvent {
  const ExchangeEvent();
}

/// Emits the cached connected exchanges before the network request runs.
class RestoreCachedExchanges extends ExchangeEvent {
  const RestoreCachedExchanges();
}

class LoadExchanges extends ExchangeEvent {
  const LoadExchanges();
}

class ConnectExchange extends ExchangeEvent {
  final CryptoExchangeId cryptoExchangeId;
  final String apiKey;
  final String? secret;
  final String? passphrase;
  const ConnectExchange({
    required this.cryptoExchangeId,
    required this.apiKey,
    this.secret,
    this.passphrase,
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
