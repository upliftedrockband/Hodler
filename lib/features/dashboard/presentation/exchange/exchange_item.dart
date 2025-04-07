import 'package:flutter/material.dart';
import 'package:identity_demo/features/dashboard/domain/exchange/exchange_dto.dart';

class ExchangeItem extends StatelessWidget {
  final ExchangeDto exchange;
  final VoidCallback onDelete;

  const ExchangeItem({
    super.key,
    required this.exchange,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(exchange.id),
      background: Container(color: Colors.red),
      onDismissed: (direction) => onDelete(),
      child: ListTile(
        leading: Image.asset(
          _getExchangeLogo(exchange.name),
          width: 40,
          height: 40,
        ),
        title: Text(exchange.name),
        subtitle:
            Text('Connected since ${_formatDate(exchange.connectedSince)}'),
        trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400),
      ),
    );
  }

  String _getExchangeLogo(String name) {
    // Hardcoded logo paths based on exchange name
    // TODO: PROVIDE LOGOS
    switch (name) {
      case 'Binance':
        return 'assets/binance_logo.png';
      case 'Coinbase Pro':
        return 'assets/coinbase_logo.png';
      case 'Kraken':
        return 'assets/kraken_logo.png';
      default:
        return 'assets/exchange_default.png';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
