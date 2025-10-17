abstract class ExchangeEvent {
  const ExchangeEvent();
}

class LoadExchanges extends ExchangeEvent {
  const LoadExchanges();
}

class ConnectExchange extends ExchangeEvent {
  final int cryptoExchangeId;
  final String apiKey;
  final String? secret;

  const ConnectExchange({
    required this.cryptoExchangeId,
    required this.apiKey,
    this.secret,
  });
}

class DisconnectExchange extends ExchangeEvent {
  final String exchangeId;

  const DisconnectExchange(this.exchangeId);
}

class SyncExchange extends ExchangeEvent {
  final String exchangeId;

  const SyncExchange(this.exchangeId);
}
