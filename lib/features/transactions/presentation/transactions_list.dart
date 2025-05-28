import 'package:flutter/material.dart';
import 'package:identity_demo/core/extensions/widget_extensions.dart';
import 'package:identity_demo/features/transactions/presentation/transaction_view.dart';
import '../../../core/widgets/section_header.dart';
import '../domain/transaction_info_dto.dart';

class TransactionsList extends StatelessWidget {
  final List<TransactionInfoDto> transactions;

  const TransactionsList({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Recent Transactions',
            icon: Icons.monetization_on,
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: ListView(
              padding: EdgeInsets.zero,
              primary: false,
              shrinkWrap: true,
              children: transactions
                  .map((transaction) => TransactionView(transaction))
                  .toList()
                  .divide(const SizedBox(height: 8)),
            ),
          ),
        ],
      ),
    );
  }
}
