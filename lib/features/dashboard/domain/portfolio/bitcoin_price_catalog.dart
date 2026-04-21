import 'package:equatable/equatable.dart';

import '../../../../core/models/fiat_amount_dto.dart';

class BitcoinPricePerCurrencyCatalogDto extends Equatable {
  final List<FiatAmountDto> catalog;

  const BitcoinPricePerCurrencyCatalogDto({required this.catalog});

  @override
  List<Object?> get props => [catalog];

  factory BitcoinPricePerCurrencyCatalogDto.fromJson(
      Map<String, dynamic> json) {
    final catalogList = (json['catalog'] as List)
        .map((item) => FiatAmountDto.fromJson(item))
        .toList();
    return BitcoinPricePerCurrencyCatalogDto(catalog: catalogList);
  }
}
