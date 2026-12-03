import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/transaction_row.dart';
import 'package:hodler/features/transactions/presentation/widgets/transactions_section.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// A ledger the size of a busy on-chain wallet import.
List<TransactionInfoDto> _ledger(int count) {
  const amount = FiatAmountDto(
    amount: 100,
    fiatCurrency: FiatCurrency.usDollar,
  );
  return List.generate(
    count,
    (i) => TransactionInfoDto(
      id: 'tx-$i',
      timestamp: DateTime(2020, 1, 1).add(Duration(minutes: i)),
      btcAmount: 0.0001,
      fiatAmount: amount,
      marketPrice: amount,
      type: i.isEven ? TransactionType.received : TransactionType.sent,
    ),
  );
}

Widget _app(List<TransactionInfoDto> transactions) {
  return MaterialApp(
    theme: AppThemes.darkTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: CustomScrollView(
        slivers: [
          TransactionsSectionSliver(
            transactions: transactions,
            allTransactions: transactions,
            filter: TransactionFilter.empty,
            sortOption: SortOption.date,
            sortOrder: SortOrder.descending,
            onFilterChanged: (_) {},
            onSortChanged: (_, _) {},
          ),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('a 2000-row ledger only builds the rows that are on screen', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_ledger(2000)));

    // The eager Column this section used to be mounted every row at once. A
    // lazy sliver mounts the visible rows plus a small cache extent.
    expect(find.byType(TransactionRow).evaluate().length, lessThan(60));
    expect(tester.takeException(), isNull);
  });

  testWidgets('scrolling a large ledger keeps the row count bounded', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_ledger(2000)));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
    await tester.pump();

    expect(find.byType(TransactionRow).evaluate().length, lessThan(60));
    expect(tester.takeException(), isNull);
  });
}
