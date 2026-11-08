import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../domain/portfolio/bitcoin_wallet_dto.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';
import '../domain/portfolio/portfolio_value_chart_dto.dart';

class PortfolioService {
  final Dio _dio;

  PortfolioService(this._dio);

  Future<Either<PortfolioSummaryDto, String>> getPortfolioSummary() async {
    const errorMessage = 'Failed to load portfolio summary';
    try {
      final response = await _dio.get('/api/Portfolio/summary');
      if (response.statusCode == 200) {
        return Left(PortfolioSummaryDto.fromJson(response.data));
      }
      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }

  Future<Either<PortfolioValueChartDto, String>>
  getPortfolioValueChart() async {
    const errorMessage = 'Failed to load portfolio chart';
    try {
      final response = await _dio.get('/api/Portfolio/valueChart');
      if (response.statusCode == 200) {
        return Left(PortfolioValueChartDto.fromJson(response.data));
      }
      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }

  Future<Either<List<BitcoinWalletDto>, String>> getConnectedWallets() async {
    const errorMessage = 'Failed to load connected wallets';
    try {
      final response = await _dio.get('/api/Portfolio/Wallets');
      if (response.statusCode == 200 && response.data != null) {
        final walletsJson =
            response.data['wallets'] ??
            response.data['Wallets'] ??
            response.data;
        final wallets = (walletsJson as List)
            .map((e) => BitcoinWalletDto.fromJson(e))
            .toList();
        return Left(wallets);
      }
      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }

  Future<Either<bool, String>> disconnectWallet(String walletId) async {
    const errorMessage = 'Failed to disconnect wallet';
    try {
      final response = await _dio.delete(
        '/api/Portfolio/Wallets/disconnect/$walletId',
      );
      if (response.statusCode == 204) {
        return const Left(true);
      }
      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }

  Future<Either<bool, String>> connectWallet({
    required List<String> addresses,
    required String name,
    required String emoji,
    required String color,
    bool treatTransactionsAsInvestments = false,
  }) async {
    final errorMessage = 'Failed to connect wallet';
    final walletAddresses = addresses
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();

    if (walletAddresses.isEmpty) {
      return Right(errorMessage);
    }

    try {
      final response = await _dio.post(
        '/api/Portfolio/Wallets/connect',
        data: {
          'addresses': walletAddresses,
          'name': name,
          'icon': emoji,
          'color': color,
          'treatTransactionsAsInvestments': treatTransactionsAsInvestments,
        },
      );
      if (response.statusCode == 200) {
        return const Left(true);
      }
      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }
}
