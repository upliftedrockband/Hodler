import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:identity_demo/features/transactions/domain/transaction_dto.dart';
import '../../../environment.dart';
import '../../dashboard/domain/portfolio/portfolio_transactions_dto.dart';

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
    } on Exception catch (ex) {
      return Right(errorMessage);
    }
  }

  Future<Either<bool, String>> addTransaction(
    AddTransactionRequestDto request,
  ) async {
    try {
      final response = await _dio.post(
        '${Environment.apiUrl}/api/Portfolio/transactions',
        data: request.toJson(),
      );

      return Left(response.statusCode == 200);
    } catch (ex) {
      var msg = (ex as DioException).response?.data['title'] ??
          "Something went wrong while adding the transaction";
      return Right(msg);
    }
  }

  Future<Either<bool, String>> updateTransaction(
    String transactionId,
    ModifyTransactionRequestDto request,
  ) async {
    try {
      final response = await _dio.post(
        '${Environment.apiUrl}/api/Portfolio/transactions/$transactionId',
        data: request.toJson(),
      );

      return Left(response.statusCode == 200);
    } catch (ex) {
      return Right("Something went wrong while updating the transaction");
    }
  }

  Future<Either<bool, String>> deleteTransaction(String transactionId) async {
    try {
      final response = await _dio.delete(
        '${Environment.apiUrl}/api/Portfolio/transactions/$transactionId',
      );

      return Left(response.statusCode == 204);
    } catch (ex) {
      return Right(ex.toString());
    }
  }
}
