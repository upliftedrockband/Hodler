import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../environment.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';
import '../domain/portfolio/portfolio_value_chart_dto.dart';
import '../domain/portfolio/bitcoin_wallet_dto.dart';

class PortfolioService {
  final Dio _dio;

  PortfolioService(this._dio);

  Future<Either<PortfolioSummaryDto, String>> getPortfolioSummary() async {
    const errorMessage = 'Failed to load portfolio summary';

    try {
      final response = await _dio.get(
        '${Environment.apiUrl}/api/Portfolio/summary',
      );

      if (response.statusCode == 200) {
        return Left(PortfolioSummaryDto.fromJson(response.data));
      }

      return Right(errorMessage);
    } on Exception catch (e) {
      debugPrint('Error loading portfolio summary: $e');
      return Right(errorMessage);
    }
  }

  Future<Either<PortfolioValueChartDto, String>>
      getPortfolioValueChart() async {
    const errorMessage = 'Failed to load portfolio chart';

    try {
      final response = await _dio.get(
        '${Environment.apiUrl}/api/Portfolio/valueChart',
      );

      if (response.statusCode == 200) {
        return Left(PortfolioValueChartDto.fromJson(response.data));
      }

      return Right(errorMessage);
    } on Exception catch (e) {
      debugPrint('Error loading portfolio chart: $e');
      return Right(errorMessage);
    }
  }

  Future<Either<List<BitcoinWalletDto>, String>> getConnectedWallets() async {
    const errorMessage = 'Failed to load connected wallets';
    try {
      final response = await _dio.get(
        '${Environment.apiUrl}/api/Portfolio/Wallets',
      );
      if (response.statusCode == 200 && response.data != null) {
        final walletsJson = response.data['wallets'] ??
            response.data['Wallets'] ??
            response.data;
        final wallets = (walletsJson as List)
            .map((e) => BitcoinWalletDto.fromJson(e))
            .toList();
        return Left(wallets);
      }
      return Right(errorMessage);
    } on Exception catch (e) {
      debugPrint('Error loading connected wallets: $e');
      return Right(errorMessage);
    }
  }

  Future<Either<bool, String>> disconnectWallet(String walletId) async {
    const errorMessage = 'Failed to disconnect wallet';
    try {
      final response = await _dio.delete(
        '${Environment.apiUrl}/api/Portfolio/Wallets/disconnect/$walletId',
      );
      if (response.statusCode == 204) {
        return const Left(true);
      }
      return Right(errorMessage);
    } on Exception catch (e) {
      debugPrint('Error disconnecting wallet: $e');
      return Right(errorMessage);
    }
  }

  Future<Either<bool, String>> connectWallet({
    required String address,
    required String name,
    required String emoji,
    required String color,
  }) async {
    const errorMessage = 'Failed to connect wallet';
    try {
      final response = await _dio.post(
        '${Environment.apiUrl}/api/Portfolio/Wallets/connect',
        data: {
          'address': address,
          'name': name,
          'icon': emoji,
          'color': color,
        },
      );

      if (response.statusCode == 200) {
        return const Left(true);
      }
      return Right(errorMessage);
    } on Exception catch (e) {
      debugPrint('Error connecting wallet: $e');
      return Right(errorMessage);
    }
  }
}
