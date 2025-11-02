import 'package:flutter/material.dart';
import 'package:identity_demo/core/constants/ui_constants.dart';
import 'package:identity_demo/core/extensions/widget_extensions.dart';
import 'package:identity_demo/features/transactions/presentation/manual_transaction_view.dart';
import '../../../core/widgets/section_header.dart';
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
        SectionHeader(
          title: 'Recent Transactions',
          icon: Icons.monetization_on,
        ),
        const SizedBox(height: 16),
        ListView(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: transactions
              .map((transaction) => ManualTransactionView(transaction))
              .toList()
              .divide(const SizedBox(height: 8)),
        ),
      ],
    );
  }
}
