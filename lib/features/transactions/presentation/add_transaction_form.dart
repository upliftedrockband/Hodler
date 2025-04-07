import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../application/transaction_bloc.dart';
import '../domain/transaction_dto.dart';

class AddTransactionForm extends StatelessWidget {
  late AddTransactionRequestDto request;

  AddTransactionForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(decoration: InputDecoration(labelText: 'Amount (BTC)')),
          DropdownButtonFormField(
            items: ['Sent', 'Received', 'Converted'].map((type) {
              return DropdownMenuItem(value: type, child: Text(type));
            }).toList(),
            onChanged: (value) {},
          ),
          ElevatedButton(
            onPressed: () =>
                context.read<TransactionBloc>().add(AddTransaction(request)),
            child: Text('Add Transaction'),
          ),
        ],
      ),
    );
  }
}
