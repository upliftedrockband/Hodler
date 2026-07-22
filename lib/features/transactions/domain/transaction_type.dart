import 'package:flutter/material.dart';

enum TransactionType {
  unknown,
  buy,
  sell,
  sent,
  received,
}

extension TransactionTypeExtension on TransactionType {
  String get sign {
    switch (this) {
      case TransactionType.buy:
      case TransactionType.received:
        return '+';
      case TransactionType.sell:
      case TransactionType.sent:
        return '-';
      default:
        return '±';
    }
  }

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

  bool get isReceiveOrBuy =>
      this == TransactionType.received || this == TransactionType.buy;

  bool get isSendOrSell =>
      this == TransactionType.sent || this == TransactionType.sell;

  bool get isWalletTransaction =>
      this == TransactionType.sent || this == TransactionType.received;

  IconData get icon {
    switch (this) {
      case TransactionType.buy:
        return Icons.add;
      case TransactionType.sell:
        return Icons.remove;
      case TransactionType.sent:
        return Icons.arrow_upward;
      case TransactionType.received:
        return Icons.arrow_downward;
      default:
        return Icons.help_outline;
    }
  }

  Color get color {
    switch (this) {
      case TransactionType.sell:
      case TransactionType.sent:
        return Color(0xFFc4454d);
      case TransactionType.buy:
      case TransactionType.received:
      default:
        return Color(0xFF19DB8A);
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
