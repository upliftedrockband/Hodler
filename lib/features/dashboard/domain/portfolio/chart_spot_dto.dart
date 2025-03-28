import 'package:identity_demo/core/models/fiat_amount_dto.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';

class ChartSpotDto {
  final DateTime date;
  final FiatAmountDto portfolioValue;

  ChartSpotDto({
    required this.date,
    required this.portfolioValue,
  });

  factory ChartSpotDto.fromJson(Map<String, dynamic> json) {
    return ChartSpotDto(
      date: DateTime.parse(json['date']),
      portfolioValue: FiatAmountDto.fromJson(json['portfolioValue']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'portfolioValue': portfolioValue,
    };
  }

  static List<ChartSpotDto> generateTestData() {
    return [
      ChartSpotDto(
          date: DateTime.now().subtract(Duration(days: 1)),
          portfolioValue: FiatAmountDto(
            amount: 1000,
            fiatCurrency: FiatCurrency.euro,
          )),
      ChartSpotDto(
        date: DateTime.now(),
        portfolioValue:
            FiatAmountDto(amount: 1050.0, fiatCurrency: FiatCurrency.euro),
      ),
    ];
  }
}
