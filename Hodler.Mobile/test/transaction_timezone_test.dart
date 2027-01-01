import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/features/transactions/domain/blockchain_transaction_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';

void main() {
  final localTime = DateTime(2026, 1, 2, 10, 35, 30);
  final apiTime = localTime.toUtc();
  const fiat = FiatAmountDto(amount: 1000, fiatCurrency: FiatCurrency.usDollar);

  test('transaction requests send timestamps in UTC with an offset', () {
    final add = AddTransactionRequestDto(
      timestamp: localTime,
      bitcoinAmount: 0.5,
      fiatAmount: fiat,
      type: TransactionType.buy,
    );
    final modify = ModifyTransactionRequestDto(
      timestamp: localTime,
      bitcoinAmount: 0.5,
      fiatAmount: fiat,
      type: TransactionType.buy,
    );

    for (final json in [add.toJson(), modify.toJson()]) {
      final timestamp = json['timestamp'] as String;
      expect(timestamp, endsWith('Z'));
      expect(DateTime.parse(timestamp).isUtc, isTrue);
      expect(DateTime.parse(timestamp), apiTime);
    }
  });

  test('transaction responses are shown in local time', () {
    final info = TransactionInfoDto.fromJson({
      'id': 'tx-1',
      'timestamp': apiTime.toIso8601String(),
      'btcAmount': 0.5,
      'fiatAmount': fiat.toJson(),
      'marketPrice': const FiatAmountDto(
        amount: 50000,
        fiatCurrency: FiatCurrency.usDollar,
      ).toJson(),
      'type': TransactionType.buy.index,
    });
    final chain = BlockchainTransactionDto.fromJson({
      'amount': 0.5,
      'transactionHash': 'abc',
      'marketPrice': const FiatAmountDto(
        amount: 50000,
        fiatCurrency: FiatCurrency.usDollar,
      ).toJson(),
      'fiatValue': fiat.toJson(),
      'timestamp': apiTime.toIso8601String(),
      'status': 1,
      'fromAddress': 'from',
      'toAddress': 'to',
      'networkFee': 0.0001,
      'fiatFee': const FiatAmountDto(
        amount: 1,
        fiatCurrency: FiatCurrency.usDollar,
      ).toJson(),
      'transactionType': TransactionType.received.index,
      'bitcoinWalletId': 'wallet-1',
    });

    for (final timestamp in [info.timestamp, chain.timestamp]) {
      expect(timestamp.isUtc, isFalse);
      expect(timestamp, localTime);
      expect(timestamp.year, localTime.year);
      expect(timestamp.month, localTime.month);
      expect(timestamp.day, localTime.day);
      expect(timestamp.hour, localTime.hour);
      expect(timestamp.minute, localTime.minute);
    }
  });

  test('transaction JSON round-trips the same instant', () {
    final original = TransactionInfoDto(
      id: 'tx-1',
      timestamp: localTime,
      btcAmount: 0.5,
      fiatAmount: fiat,
      marketPrice: const FiatAmountDto(
        amount: 50000,
        fiatCurrency: FiatCurrency.usDollar,
      ),
      type: TransactionType.buy,
    );
    final decoded = TransactionInfoDto.fromJson(original.toJson());

    expect(decoded.timestamp, original.timestamp);
    expect(decoded.timestamp.isUtc, isFalse);
  });
}
