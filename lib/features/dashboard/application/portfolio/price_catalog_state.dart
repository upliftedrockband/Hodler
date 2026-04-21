import 'package:equatable/equatable.dart';

import '../../domain/portfolio/bitcoin_price_catalog.dart';

abstract class PriceCatalogState extends Equatable {
  const PriceCatalogState();

  @override
  List<Object?> get props => [];
}

class PriceCatalogInitial extends PriceCatalogState {}

class PriceCatalogLoading extends PriceCatalogState {}

class PriceCatalogConnected extends PriceCatalogState {}

class PriceCatalogUpdated extends PriceCatalogState {
  final BitcoinPricePerCurrencyCatalogDto priceCatalog;

  const PriceCatalogUpdated({required this.priceCatalog});

  @override
  List<Object?> get props => [priceCatalog];
}

class PriceCatalogError extends PriceCatalogState {
  final String message;

  const PriceCatalogError({required this.message});

  @override
  List<Object?> get props => [message];
}
