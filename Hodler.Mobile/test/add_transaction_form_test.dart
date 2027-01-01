import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/data/transaction_service.dart';
import 'package:hodler/features/transactions/domain/transaction_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_error_keys.dart';
import 'package:hodler/features/transactions/presentation/add_transaction_form.dart';
import 'package:hodler/features/transactions/presentation/money_input_field.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// A save that never resolves on its own, so the test controls when the API
/// answers. This mirrors the slow `/api/Portfolio/transactions` response that
/// used to leave the form in a silent pending state.
class _PendingTransactionService extends TransactionService {
  _PendingTransactionService() : super(Dio());

  final completer = Completer<Either<bool, String>>();
  AddTransactionRequestDto? capturedRequest;

  @override
  Future<Either<bool, String>> addTransaction(
    AddTransactionRequestDto request,
  ) {
    capturedRequest = request;
    return completer.future;
  }
}

/// Serves a fixed market price so the form's autofill can be asserted without
/// touching the network.
class _FixedPriceService extends TransactionService {
  _FixedPriceService(this.price) : super(Dio());

  final FiatAmountDto price;
  DateTime? requestedDate;
  FiatCurrency? requestedCurrency;

  @override
  Future<Either<FiatAmountDto, String>> getBitcoinPriceAtDate({
    required DateTime date,
    required FiatCurrency fiatCurrency,
  }) async {
    requestedDate = date;
    requestedCurrency = fiatCurrency;
    return Left(price);
  }
}

Future<void> _pumpForm(
  WidgetTester tester,
  TransactionBloc bloc, {
  TransactionService? transactionService,
  Size surfaceSize = const Size(400, 900),
}) async {
  transactionService ??= _FixedPriceService(
    const FiatAmountDto(amount: 50000, fiatCurrency: FiatCurrency.usDollar),
  );
  await tester.binding.setSurfaceSize(surfaceSize);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    BlocProvider<TransactionBloc>.value(
      value: bloc,
      child: MaterialApp(
        theme: AppThemes.darkTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddTransactionForm(
                      initialSourceType: TransactionSourceType.cryptoExchange,
                      initialExchangeId: CryptoExchangeId.kraken,
                      transactionService: transactionService,
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Finder _moneyField(int index) => find.descendant(
  of: find.byType(MoneyInputField).at(index),
  matching: find.byType(TextFormField),
);

String _moneyFieldText(WidgetTester tester, int index) =>
    tester.widget<TextFormField>(_moneyField(index)).controller!.text;

void main() {
  testWidgets(
    'a save that times out keeps the form open, shows the explanation and '
    'preserves the entered values',
    (tester) async {
      final service = _PendingTransactionService();
      final bloc = TransactionBloc(service);
      addTearDown(bloc.close);

      await _pumpForm(tester, bloc);

      await tester.enterText(_moneyField(0), '0.25');
      await tester.enterText(_moneyField(1), '12000');
      await tester.tap(find.text('Buy'));
      await tester.pumpAndSettle();

      final submit = find.widgetWithText(ElevatedButton, 'Add Transaction');
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pump();

      // The button reflects the in-flight save and the form stays put.
      expect(find.text('Saving…'), findsOneWidget);
      expect(find.byType(AddTransactionForm), findsOneWidget);
      expect(
        service.capturedRequest?.type,
        isNotNull,
        reason: 'tapping submit should dispatch the add request',
      );
      expect(find.textContaining('did not confirm in time'), findsNothing);

      service.completer.complete(const Right(TransactionErrorKeys.timedOut));
      await tester.pumpAndSettle();

      expect(find.byType(AddTransactionForm), findsOneWidget);
      expect(
        find.widgetWithText(ElevatedButton, 'Add Transaction'),
        findsOneWidget,
      );
      expect(find.textContaining('did not confirm in time'), findsOneWidget);
      // Nothing the user typed is thrown away on a failed save.
      expect(_moneyFieldText(tester, 0), '0.25');
      expect(_moneyFieldText(tester, 1), '12000');
    },
  );

  testWidgets('a save that succeeds closes the form', (tester) async {
    final service = _PendingTransactionService();
    final bloc = TransactionBloc(service);
    addTearDown(bloc.close);

    await _pumpForm(tester, bloc);

    await tester.enterText(_moneyField(0), '0.25');
    await tester.enterText(_moneyField(1), '12000');
    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();

    final submit = find.widgetWithText(ElevatedButton, 'Add Transaction');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pump();

    service.completer.complete(const Left(true));
    await tester.pumpAndSettle();

    expect(find.byType(AddTransactionForm), findsNothing);
  });

  testWidgets(
    'entering the bitcoin amount prefills fiat without changing the date',
    (tester) async {
      final service = _PendingTransactionService();
      final priceService = _FixedPriceService(
        const FiatAmountDto(amount: 50000, fiatCurrency: FiatCurrency.usDollar),
      );
      final bloc = TransactionBloc(service);
      addTearDown(bloc.close);

      await _pumpForm(tester, bloc, transactionService: priceService);

      await tester.enterText(_moneyField(0), '0.2');
      // Let the input debounce fire, then the price request settle.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(priceService.requestedDate, isNotNull);
      expect(priceService.requestedCurrency, FiatCurrency.usDollar);
      expect(_moneyFieldText(tester, 1), '10000');
      expect(find.textContaining('Market Price'), findsOneWidget);
    },
  );

  testWidgets(
    'changing the date prefills the fiat amount from the market price',
    (tester) async {
      final service = _PendingTransactionService();
      final priceService = _FixedPriceService(
        const FiatAmountDto(amount: 50000, fiatCurrency: FiatCurrency.usDollar),
      );
      final bloc = TransactionBloc(service);
      addTearDown(bloc.close);

      await _pumpForm(
        tester,
        bloc,
        transactionService: priceService,
        // The time picker dialog is wider than a 400px test surface.
        surfaceSize: const Size(600, 900),
      );

      // Accepting the date and time pickers without changing the day still runs
      // the same "date changed" path.
      final calendarIcon = find.byIcon(Icons.calendar_month);
      await tester.ensureVisible(calendarIcon);
      await tester.pumpAndSettle();
      await tester.tap(calendarIcon);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.enterText(_moneyField(0), '0.5');
      await tester.pumpAndSettle();

      expect(priceService.requestedDate, isNotNull);
      expect(priceService.requestedCurrency, FiatCurrency.usDollar);
      expect(_moneyFieldText(tester, 1), '25000');
      expect(find.textContaining('Market Price'), findsOneWidget);
    },
  );

  testWidgets('a decimal comma is accepted and submitted as a number', (
    tester,
  ) async {
    final service = _PendingTransactionService();
    final bloc = TransactionBloc(service);
    addTearDown(bloc.close);

    await _pumpForm(tester, bloc);

    await tester.enterText(_moneyField(0), '0,5');
    await tester.enterText(_moneyField(1), '12000,50');
    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();

    final submit = find.widgetWithText(ElevatedButton, 'Add Transaction');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(submit).onPressed, isNotNull);
    expect(find.text('Please enter a valid number'), findsNothing);

    await tester.tap(submit);
    await tester.pump();

    expect(service.capturedRequest?.bitcoinAmount, 0.5);
    expect(service.capturedRequest?.fiatAmount.amount, 12000.5);

    service.completer.complete(const Left(true));
    await tester.pumpAndSettle();
  });

  testWidgets('an invalid amount shows inline validation feedback', (
    tester,
  ) async {
    final service = _PendingTransactionService();
    final bloc = TransactionBloc(service);
    addTearDown(bloc.close);

    await _pumpForm(tester, bloc);

    await tester.enterText(_moneyField(0), '0,5,1');
    await tester.pumpAndSettle();

    expect(find.text('Please enter a valid number'), findsOneWidget);
    final submit = find.widgetWithText(ElevatedButton, 'Add Transaction');
    await tester.ensureVisible(submit);
    expect(tester.widget<ElevatedButton>(submit).onPressed, isNull);
  });

  testWidgets('a fiat amount typed by the user is not overwritten', (
    tester,
  ) async {
    final service = _PendingTransactionService();
    final priceService = _FixedPriceService(
      const FiatAmountDto(amount: 50000, fiatCurrency: FiatCurrency.usDollar),
    );
    final bloc = TransactionBloc(service);
    addTearDown(bloc.close);

    await _pumpForm(
      tester,
      bloc,
      transactionService: priceService,
      surfaceSize: const Size(600, 900),
    );

    await tester.enterText(_moneyField(0), '0.5');
    await tester.enterText(_moneyField(1), '30000');
    await tester.pumpAndSettle();

    final calendarIcon = find.byIcon(Icons.calendar_month);
    await tester.ensureVisible(calendarIcon);
    await tester.pumpAndSettle();
    await tester.tap(calendarIcon);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(_moneyFieldText(tester, 1), '30000');
  });
}
