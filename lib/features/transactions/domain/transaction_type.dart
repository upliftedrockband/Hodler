enum TransactionType {
  unknown,
  buy,
  sell,
  sent,
  received,
}

extension TransactionTypeExtension on TransactionType {
  String get label {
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

  static TransactionType fromValue(String value) {
    switch (value.toLowerCase()) {
      case 'buy':
        return TransactionType.buy;
      case 'sell':
        return TransactionType.sell;
      case 'sent':
        return TransactionType.sent;
      case 'received':
        return TransactionType.received;
      default:
        return TransactionType.unknown;
    }
  }

  int toJson() => index.toInt();
}
