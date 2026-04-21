import 'package:flutter/material.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/extensions/widget_extensions.dart';
import 'package:hodler/features/transactions/presentation/transaction_view.dart';

import '../domain/transaction_info_dto.dart';

class TransactionsView extends StatelessWidget {
  final List<TransactionInfoDto> transactions;

  const TransactionsView({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Gaps.gap24,
        ListView(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: transactions
              .map((transaction) => TransactionView(transaction))
              .toList()
              .divide(const SizedBox(height: 8)),
        ),
      ],
    );
  }
}
