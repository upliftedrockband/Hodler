enum TransactionType {
  buy,
  sell,
  sent,
  received,
  unknown,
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
    }
  }
}
