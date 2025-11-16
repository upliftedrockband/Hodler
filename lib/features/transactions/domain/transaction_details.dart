import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';

abstract class TransactionDetails {
  String get identifier;

  DateTime get timestamp;

  double get btcAmount;

  FiatAmountDto get fiatAmountOrValue;

  FiatAmountDto get marketPrice;

  TransactionType get transactionType;
}
