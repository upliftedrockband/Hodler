import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../environment.dart';
import '../domain/portfolio/chart_candle_dto.dart';
import '../domain/portfolio/portfolio_info_dto.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';

class PortfolioService {
  final Dio _dio;

  PortfolioService(this._dio);

  Future<Either<PortfolioSummaryDto, String>> getPortfolioSummary() async {
    try {
      final response = await _dio.get(
        '${Environment.apiUrl}/api/Portfolio/summary',
      );

      if (response.statusCode == 200) {
        return Left(PortfolioSummaryDto.fromJson(response.data));
      }

      return Right('Failed to load portfolio summary');
    } on Exception {
      return Right('Failed to load portfolio summary');
    }
  }

  Future<Either<List<ChartCandleDto>, String>> getPortfolioValueChart() async {
    final response = await _dio.get(
      '${Environment.apiUrl}/api/Portfolio/valueChart',
    );

    if (response.statusCode == 200) {
      var spots = response.data as List;
      return Left(spots.map((c) => ChartCandleDto.fromJson(c)).toList());
    }

    return Right('Failed to load portfolio chart');
  }
}
