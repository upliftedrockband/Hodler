abstract class ExchangeEvent {
  const ExchangeEvent();
}

class LoadExchanges extends ExchangeEvent {
  const LoadExchanges();
}

class AddExchange extends ExchangeEvent {
  final String exchangeName;
  final String? apiKey;
  final String? secret;
  final bool isApiKeyBased;

  const AddExchange({
    required this.exchangeName,
    this.apiKey,
    this.secret,
    required this.isApiKeyBased,
  });
}

class RemoveExchange extends ExchangeEvent {
  final String exchangeId;

  const RemoveExchange(this.exchangeId);
}
