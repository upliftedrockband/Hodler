import 'package:hodler/core/models/fiat_amount_dto.dart';

/// One year of performance as calculated by the backend. The app only formats
/// these values; it must not derive them from the chart points.
class YearlyPerformanceDto {
  final int year;

  /// Signed value change of the year: negative means the portfolio fell.
  final double fiatDelta;

  /// Signed percentage change relative to the first chart point of the year.
  final double percentageChange;

  final FiatAmountDto yearEndValue;

  /// Net invested amount shown on the year detail page.
  final FiatAmountDto fiatNetInvested;

  YearlyPerformanceDto({
    required this.year,
    required this.fiatDelta,
    required this.percentageChange,
    required this.yearEndValue,
    required this.fiatNetInvested,
  });

  factory YearlyPerformanceDto.fromJson(Map<String, dynamic> json) {
    final rawDelta = json['fiatDelta'];
    return YearlyPerformanceDto(
      year: json['year'] as int,
      // Older cached charts stored the delta as a {amount, fiatCurrency} object.
      fiatDelta: rawDelta is num
          ? rawDelta.toDouble()
          : (rawDelta?['amount'] as num?)?.toDouble() ?? 0,
      percentageChange: (json['percentageChange'] as num).toDouble(),
      yearEndValue: FiatAmountDto.fromJson(json['yearEndValue']),
      fiatNetInvested: FiatAmountDto.fromJson(json['fiatNetInvested']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'year': year,
      'fiatDelta': fiatDelta,
      'percentageChange': percentageChange,
      'yearEndValue': yearEndValue.toJson(),
      'fiatNetInvested': fiatNetInvested.toJson(),
    };
  }
}
