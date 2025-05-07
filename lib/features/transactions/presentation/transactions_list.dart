import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/extensions/widget_extensions.dart';
import 'package:identity_demo/features/transactions/presentation/transaction_view.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/section_header.dart';

import '../application/transaction_bloc.dart';
import '../domain/transaction_info_dto.dart';
import '../domain/transaction_type.dart';

class TransactionsList extends StatefulWidget {
  TransactionsList({super.key});

  var currentTransactions = <TransactionInfoDto>[];

  @override
  State<TransactionsList> createState() => _PortfolioValueViewState();
}

class _PortfolioValueViewState extends State<TransactionsList> {
  final notificationService = getIt<NotificationService>();

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionError) {
          notificationService.error(context, state.message);
        } else if (state is TransactionLoading) {
          if (!ScaffoldMessenger.of(context).mounted) {
            notificationService.showSnackBar(context, 'Loading...');
          }
        } else if (state is TransactionAdded) {
          notificationService.success(
              context, 'Transaction added successfully!');
        } else if (state is TransactionDeleted) {
          notificationService.success(
              context, 'Transaction deleted successfully!');
        } else {
          notificationService.hideCurrentSnackBar(context);
          setState(() {});
        }
      },
      child: _buildTransactionBloc(
        context,
        context.watch<TransactionBloc>().state,
      ),
    );
  }

  Widget _buildTransactionBloc(context, state) {
    if (state is TransactionLoading) {
      return LoadingIndicator();
    } else if (state is TransactionsLoaded) {
      widget.currentTransactions = state.transactions;

      if (widget.currentTransactions.isEmpty) {
        return _buildNoTransactionsSection(context);
      }

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildTransactionsListSection(context),
          ],
        ),
      );
    } else {
      return SizedBox.shrink();
    }
  }

  Widget _buildTransactionsListSection(
    BuildContext context,
  ) {
    var transactions = widget.currentTransactions
        .map((transaction) => TransactionView(transaction))
        .toList();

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
            height: MediaQuery.of(context).size.height,
            child: ListView(
              padding: EdgeInsets.zero,
              primary: false,
              shrinkWrap: true,
              children: transactions.divide(const SizedBox(height: 8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoTransactionsSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                //todo: fix. image not shown
                'assets/empty_states/astronaut_confused..svg',
                width: 200,
                height: 200,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),
              Text(
                'No Transactions Found',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF14181B),
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                // todo: fix. shouldn't appear when empty
                'We couldn\'t find any transactions matching your current filters. Try adjusting your search criteria or date range to see more results.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF57636C),
                      fontSize: 14,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
