import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../environment.dart';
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
}
