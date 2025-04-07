enum TransactionType {
  unknown,
  buy,
  sell,
  sent,
  received,
  converted,
}

extension TransactionTypeExtension on TransactionType {
  String get value {
    switch (this) {
      case TransactionType.buy:
        return 'Buy';
      case TransactionType.sell:
        return 'Sell';
      case TransactionType.unknown:
        return 'Unknown';
      case TransactionType.sent:
        return 'Sent';
      case TransactionType.received:
        return 'Received';
      case TransactionType.converted:
        return 'Converted';
    }
  }
}
