import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:identity_demo/features/dashboard/domain/portfolio/portfolio_info_dto.dart';
import 'package:identity_demo/features/transactions/domain/transaction_dto.dart';
import '../../../environment.dart';

class TransactionService {
  final Dio _dio;

  TransactionService(this._dio);

  Future<Either<PortfolioTransactionsDto, String>>
      getPortfolioTransactions() async {
    const errorMessage = 'Failed to load portfolio transactions';

    try {
      final response = await _dio.get(
        '${Environment.apiUrl}/api/Portfolio/transactions',
      );

      if (response.statusCode == 200) {
        return Left(PortfolioTransactionsDto.fromJson(response.data));
      }

      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }

  Future<Either<PortfolioTransactionsDto, String>> addTransaction(
    AddTransactionRequestDto request,
  ) async {
    const errorMessage = 'Failed to add transaction';

    try {
      final response = await _dio.post(
        '${Environment.apiUrl}/api/Portfolio/transaction',
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        return Left(PortfolioTransactionsDto.fromJson(response.data));
      }

      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }

  deleteTransaction(request) {
    // TODO : Implement deleteTransaction
    // await _transactionService
    //     .delete('/portfolio/transaction/${event.transaction}');
  }
}
