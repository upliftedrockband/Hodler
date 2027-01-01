import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_transactions_dto.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/data/transaction_service.dart';
import 'package:hodler/features/transactions/domain/transaction_error_keys.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/transactions.dart';
import 'package:hodler/l10n/app_localizations.dart';

const _fiat = FiatAmountDto(amount: 100, fiatCurrency: FiatCurrency.usDollar);

class _CsvAdapter implements HttpClientAdapter {
  _CsvAdapter({this.statusCode = 200});

  final int statusCode;
  RequestOptions? lastOptions;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    if (statusCode != 200) {
      return ResponseBody.fromString('error', statusCode);
    }
    return ResponseBody.fromBytes(
      'date,instrumentType\n'.codeUnits,
      200,
      headers: {
        Headers.contentTypeHeader: ['text/csv'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _CsvService extends TransactionService {
  _CsvService({this.bytes, this.error}) : super(Dio());

  final Uint8List? bytes;
  final String? error;

  @override
  Future<Either<Uint8List, String>> exportTransactionsCsv() async {
    if (error != null) return Right(error!);
    return Left(bytes!);
  }
}

class _PageExportService extends TransactionService {
  _PageExportService() : super(Dio());

  int exportCalls = 0;

  @override
  Future<Either<PortfolioTransactionsDto, String>>
  getPortfolioTransactions() async {
    return Left(
      PortfolioTransactionsDto(
        id: 'portfolio-1',
        transactions: [
          TransactionInfoDto(
            id: 'tx-1',
            timestamp: DateTime(2026, 1, 1),
            btcAmount: 0.01,
            fiatAmount: _fiat,
            marketPrice: _fiat,
            type: TransactionType.buy,
          ),
        ],
        netBtc: 0.01,
        netFiatAmount: const FiatAmountDto(
          amount: -100,
          fiatCurrency: FiatCurrency.usDollar,
        ),
      ),
    );
  }

  @override
  Future<Either<Uint8List, String>> exportTransactionsCsv() async {
    exportCalls++;
    return const Right(TransactionErrorKeys.exportFailed);
  }
}

void main() {
  test(
    'exportTransactionsCsv posts the CSV format and returns the bytes',
    () async {
      final adapter = _CsvAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = adapter;
      final service = TransactionService(dio);

      final result = await service.exportTransactionsCsv();

      result.fold(
        (bytes) => expect(String.fromCharCodes(bytes), 'date,instrumentType\n'),
        (_) => fail('expected CSV bytes'),
      );
      final options = adapter.lastOptions!;
      expect(options.path, '/api/Portfolio/export');
      expect(options.responseType, ResponseType.bytes);
      final body = options.data as Map;
      expect(body['format'], 'csv');
      expect(body['acknowledgePlaintext'], isTrue);
    },
  );

  test('exportTransactionsCsv reports a failed request', () async {
    final adapter = _CsvAdapter(statusCode: 500);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = adapter;
    final service = TransactionService(dio);

    final result = await service.exportTransactionsCsv();

    expect(result.isRight(), isTrue);
    result.fold((_) => fail('expected failure'), (error) {
      expect(error, TransactionErrorKeys.exportFailed);
    });
  });

  group('TransactionBloc export', () {
    test('emits TransactionsExported with the CSV bytes', () async {
      final bytes = Uint8List.fromList('date,instrumentType\n'.codeUnits);
      final bloc = TransactionBloc(_CsvService(bytes: bytes));

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<TransactionsExported>().having((s) => s.bytes, 'bytes', bytes),
        ]),
      );

      bloc.add(const ExportTransactions());
      await bloc.close();
    });

    test('emits TransactionError on export failure', () async {
      final bloc = TransactionBloc(
        _CsvService(error: TransactionErrorKeys.exportFailed),
      );

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<TransactionError>().having(
            (s) => s.message,
            'message',
            TransactionErrorKeys.exportFailed,
          ),
        ]),
      );

      bloc.add(const ExportTransactions());
      await bloc.close();
    });
  });

  testWidgets('transactions page exports CSV from the app bar icon', (
    tester,
  ) async {
    getIt.registerSingleton<NotificationService>(NotificationService());
    addTearDown(getIt.reset);
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final service = _PageExportService();
    final bloc = TransactionBloc(service);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      BlocProvider<TransactionBloc>.value(
        value: bloc,
        child: MaterialApp(
          theme: AppThemes.darkTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TransactionsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final appBar = find.byType(AppBar);
    expect(
      find.descendant(
        of: appBar,
        matching: find.byIcon(Icons.download_rounded),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: appBar,
        matching: find.byIcon(Icons.visibility_outlined),
      ),
      findsOneWidget,
    );
    expect(find.text('Export'), findsNothing);

    await tester.tap(find.byTooltip('Export'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(service.exportCalls, 1);
    expect(find.text('Failed to export transactions'), findsOneWidget);
  });
}
