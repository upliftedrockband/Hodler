import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/utils/global_constants.dart';

import '../application/transaction_bloc.dart';
import '../domain/transaction_dto.dart';
import '../../../core/models/fiat_amount_dto.dart';
import '../../../core/models/fiat_currency.dart';

class AddTransactionForm extends StatefulWidget {
  const AddTransactionForm({super.key});

  @override
  State<AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<AddTransactionForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _btcAmountController = TextEditingController();
  final TextEditingController _fiatAmountController = TextEditingController();
  DateTime? _selectedDate;
  int? _selectedTransactionType;
  int? _selectedCryptoExchange;
  FiatCurrency? _selectedFiatCurrency;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Date Picker
            TextFormField(
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Date'),
              onTap: () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: GlobalConstants.bitcoinWhitePaperPublicationDate,
                  lastDate: DateTime.now(),
                );
                if (pickedDate != null) {
                  setState(() {
                    _selectedDate = pickedDate;
                  });
                }
              },
              controller: TextEditingController(
                text: _selectedDate != null
                    ? _selectedDate!.toLocal().toString().split(' ')[0]
                    : '',
              ),
              validator: (value) =>
                  _selectedDate == null ? 'Please select a date' : null,
            ),

            // Bitcoin Amount
            TextFormField(
              controller: _btcAmountController,
              decoration: const InputDecoration(labelText: 'Amount (BTC)'),
              keyboardType: TextInputType.number,
              validator: (value) =>
                  value == null || value.isEmpty ? 'Enter BTC amount' : null,
            ),

            // Fiat Amount
            TextFormField(
              controller: _fiatAmountController,
              decoration: const InputDecoration(labelText: 'Fiat Amount'),
              keyboardType: TextInputType.number,
              validator: (value) =>
                  value == null || value.isEmpty ? 'Enter fiat amount' : null,
            ),

            // Fiat Currency Dropdown
            DropdownButtonFormField<FiatCurrency>(
              decoration: const InputDecoration(labelText: 'Fiat Currency'),
              items: FiatCurrency.values.skip(1).map((currency) {
                return DropdownMenuItem(
                  value: currency,
                  child: Text(currency.value),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedFiatCurrency = value;
                });
              },
              validator: (value) =>
                  value == null ? 'Please select a fiat currency' : null,
            ),

            // Transaction Type Dropdown
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: 'Transaction Type'),
              items: const [
                DropdownMenuItem(value: 1, child: Text('Buy')),
                DropdownMenuItem(value: 2, child: Text('Sell')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedTransactionType = value;
                });
              },
              validator: (value) =>
                  value == null ? 'Please select a transaction type' : null,
            ),

            // Crypto Exchange Dropdown
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: 'Crypto Exchange'),
              items: const [
                DropdownMenuItem(value: 1, child: Text('BitPanda')),
                DropdownMenuItem(value: 2, child: Text('Kraken')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCryptoExchange = value;
                });
              },
              validator: (value) =>
                  value == null ? 'Please select a crypto exchange' : null,
            ),

            // Submit Button
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  final fiatAmount = FiatAmountDto(
                    amount: double.parse(_fiatAmountController.text),
                    fiatCurrency: _selectedFiatCurrency!,
                  );

                  final request = AddTransactionRequestDto(
                    date: _selectedDate!,
                    bitcoinAmount: double.parse(_btcAmountController.text),
                    fiatAmount: fiatAmount,
                    type: _selectedTransactionType!,
                    cryptoExchange: _selectedCryptoExchange,
                  );

                  context.read<TransactionBloc>().add(AddTransaction(request));
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Add Transaction'),
            ),
          ],
        ),
      ),
    );
  }
}
