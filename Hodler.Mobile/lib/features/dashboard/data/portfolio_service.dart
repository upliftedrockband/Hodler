import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:hodler/core/utils/wallet_icons.dart';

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

  /// Queues an asynchronous retry of the wallet's on-chain history import.
  Future<Either<bool, String>> retryWalletSync(String walletId) async {
    const errorMessage = 'Failed to retry wallet sync';
    try {
      final response = await _dio.post('/api/Portfolio/Wallets/$walletId/sync');
      if (response.statusCode == 202 ||
          response.statusCode == 204 ||
          response.statusCode == 200) {
        return const Left(true);
      }
      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }

  Future<Either<bool, String>> updateWallet({
    required String walletId,
    required String name,
    required String icon,
    required String color,
  }) async {
    const errorMessage = 'Failed to update wallet';
    try {
      final response = await _dio.put(
        '/api/Portfolio/Wallets/$walletId',
        data: {'name': name, 'icon': icon, 'color': color},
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
    String? brand,
  }) async {
    final errorMessage = 'Failed to connect wallet';
    final walletAddresses = addresses
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();

    if (walletAddresses.isEmpty) {
      return Right(errorMessage);
    }

    Future<Response<dynamic>> postConnect(String icon) => _dio.post(
      '/api/Portfolio/Wallets/connect',
      data: {
        'addresses': walletAddresses,
        'name': name,
        'icon': icon,
        'color': color,
        'treatTransactionsAsInvestments': treatTransactionsAsInvestments,
        'brand': ?brand,
      },
    );

    try {
      final response = await postConnect(emoji);
      if (response.statusCode == 200) {
        return const Left(true);
      }
      return Right(errorMessage);
    } on DioException catch (error) {
      final serverMessage = error.response?.data;
      if (serverMessage is String && serverMessage.trim().isNotEmpty) {
        return Right(serverMessage.trim());
      }
      // Servers older than the brand-avatar change reject any icon that is not
      // a single grapheme, which would fail the whole connection. Retry once
      // with the plain default icon so the wallet still connects; only a
      // rejected avatar is downgraded, not the address import itself.
      if (error.response?.statusCode == 400 && WalletIcons.isBrand(emoji)) {
        try {
          final retry = await postConnect(WalletIcons.defaultCodePoint);
          if (retry.statusCode == 200) {
            return const Left(true);
          }
        } on Exception {
          // Fall through to the generic failure below.
        }
      }
      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }
}
