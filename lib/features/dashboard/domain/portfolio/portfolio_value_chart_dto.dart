import 'package:hodler/core/models/fiat_amount_dto.dart';

import 'chart_spot_dto.dart';
import 'yearly_performance_dto.dart';

class PortfolioValueChartDto {
  final List<ChartSpotDto> spots;
  final FiatAmountDto portfolioValueInFiat;
  final double fiatReturnOnInvestmentPercentage;
  final List<YearlyPerformanceDto> yearlyPerformance;

  PortfolioValueChartDto({
    required this.spots,
    required this.portfolioValueInFiat,
    required this.fiatReturnOnInvestmentPercentage,
    required this.yearlyPerformance,
  });

  factory PortfolioValueChartDto.fromJson(Map<String, dynamic> json) {
    return PortfolioValueChartDto(
      spots: (json['spots'] as List)
          .map((item) => ChartSpotDto.fromJson(item))
          .toList(),
      portfolioValueInFiat: FiatAmountDto.fromJson(
        json['portfolioValueInFiat'],
      ),
      fiatReturnOnInvestmentPercentage: json['fiatReturnOnInvestmentPercentage']
          .toDouble(),
      yearlyPerformance: (json['yearlyPerformance'] as List? ?? const [])
          .map((item) => YearlyPerformanceDto.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'spots': spots.map((spot) => spot.toJson()).toList(),
      'portfolioValueInFiat': portfolioValueInFiat.toJson(),
      'fiatReturnOnInvestmentPercentage': fiatReturnOnInvestmentPercentage,
      'yearlyPerformance': yearlyPerformance
          .map((year) => year.toJson())
          .toList(),
    };
  }
}
