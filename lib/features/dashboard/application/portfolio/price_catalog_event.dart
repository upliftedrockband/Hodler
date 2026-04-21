import 'package:equatable/equatable.dart';

import '../../domain/portfolio/bitcoin_price_catalog.dart';

abstract class PriceCatalogEvent extends Equatable {
  const PriceCatalogEvent();

  @override
  List<Object?> get props => [];
}

class ConnectToPriceCatalogHub extends PriceCatalogEvent {}

class BitcoinPriceUpdated extends PriceCatalogEvent {
  final BitcoinPricePerCurrencyCatalogDto priceCatalog;

  const BitcoinPriceUpdated({required this.priceCatalog});

  @override
  List<Object?> get props => [priceCatalog];
}
