import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/models/fiat_amount_dto.dart';
import 'package:identity_demo/core/utils/global_constants.dart';
import 'package:identity_demo/core/services/notification_service.dart';
import 'package:identity_demo/features/transactions/application/transaction_bloc.dart';
import 'package:identity_demo/features/transactions/domain/transaction_dto.dart';
import 'package:identity_demo/features/transactions/presentation/fiat_currency_autocomplete_field.dart';

import '../../../core/utils/dependency_injection.dart';
import '../domain/transaction_type.dart';

class AddTransactionForm extends StatefulWidget {
  const AddTransactionForm({super.key});

  @override
  State<AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<AddTransactionForm> {
  final notificationService = getIt<NotificationService>();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _btcAmountController = TextEditingController();
  final TextEditingController _fiatAmountController = TextEditingController();
  final FiatCurrencyAutocompleteField _fiatCurrencyField =
      FiatCurrencyAutocompleteField();

  DateTime? _selectedDate;
  TransactionType? _selectedTransactionType;
  int? _selectedCryptoExchange;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    const fieldPadding = EdgeInsets.all(10.0);
    var decimalInputFormatter =
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'));

    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Transaction Details'),
              Padding(
                padding: fieldPadding,
                child: TextFormField(
                  readOnly: true,
                  decoration: InputDecoration(
                    hintText: 'YYYY-MM-DD',
                    border: const OutlineInputBorder(),
                    labelText: 'Date',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_month),
                      onPressed: _pickDate,
                    ),
                  ),
                  controller: TextEditingController(
                    text:
                        _selectedDate?.toLocal().toString().split(' ')[0] ?? '',
                  ),
                  validator: (value) =>
                      _selectedDate == null ? 'when did you buy/sell?' : null,
                ),
              ),
              _buildTransactionTypeSegmentedControl(),
              const SizedBox(height: 20),
              _buildSectionHeader('Amounts'),
              Padding(
                padding: fieldPadding,
                child: TextFormField(
                  controller: _btcAmountController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Bitcoin Amount',
                    hintText: '0.00',
                    hintStyle: TextStyle(color: Colors.grey),
                    suffixIcon: Icon(Icons.currency_bitcoin),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [decimalInputFormatter],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'How much bitcoin?';
                    }

                    if (double.tryParse(value) == null) return 'Invalid number';
                    return null;
                  },
                ),
              ),
              Padding(
                padding: fieldPadding,
                child: TextFormField(
                  controller: _fiatAmountController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Fiat Amount',
                    hintText: '0.00',
                    hintStyle: TextStyle(color: Colors.grey),
                    suffixIcon: Icon(Icons.attach_money),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [decimalInputFormatter],
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'How much fiat?';
                    if (double.tryParse(value) == null) return 'Invalid number';
                    return null;
                  },
                ),
              ),
              _fiatCurrencyField,
              const SizedBox(height: 20),
              _buildSectionHeader('Exchange Details'),
              _buildCryptoExchangeDropdown(),
              const SizedBox(height: 30),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String text) => Padding(
        padding: EdgeInsets.all(10.0),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );

  Widget _buildTransactionTypeSegmentedControl() {
    var theme = Theme.of(context);
    var optionTextStyle = theme.textTheme.bodyLarge?.copyWith(
      fontFamily: 'Inter',
      color: theme.colorScheme.onPrimary,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.0,
    );

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<TransactionType>(
          style: SegmentedButton.styleFrom(
            backgroundColor: theme.colorScheme.surface,
            selectedBackgroundColor: theme.colorScheme.primary,
          ),
          segments: [
            ButtonSegment(
              value: TransactionType.buy,
              label: Text(
                TransactionType.buy.value,
                style: optionTextStyle,
              ),
            ),
            ButtonSegment(
              value: TransactionType.sell,
              label: Text(
                TransactionType.sell.value,
                style: optionTextStyle,
              ),
            ),
          ],
          selected: {_selectedTransactionType ?? TransactionType.buy},
          onSelectionChanged: (Set<TransactionType> selection) {
            setState(() => _selectedTransactionType = selection.first);
          },
        ),
      ),
    );
  }

  Widget _buildCryptoExchangeDropdown() => Padding(
        padding: const EdgeInsets.all(10.0),
        child: DropdownButtonFormField<int>(
          decoration: const InputDecoration(
            hintText: 'Optional',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          items: const [
            DropdownMenuItem(value: 1, child: Text('BitPanda')),
            DropdownMenuItem(value: 2, child: Text('Kraken')),
          ],
          onChanged: (value) => setState(() => _selectedCryptoExchange = value),
        ),
      );

  Widget _buildSubmitButton() => SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _isSubmitting ? null : _addTransaction,
          icon: _isSubmitting
              ? const SizedBox.shrink()
              : const Icon(Icons.add_chart_rounded),
          label: _isSubmitting
              ? const CircularProgressIndicator()
              : const Text('Add Transaction'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      );

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: GlobalConstants.bitcoinWhitePaperPublicationDate,
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) setState(() => _selectedDate = pickedDate);
  }

  Future<void> _addTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final request = AddTransactionRequestDto(
        date: _selectedDate!,
        bitcoinAmount: double.parse(_btcAmountController.text),
        fiatAmount: FiatAmountDto(
          amount: double.parse(_fiatAmountController.text),
          fiatCurrency: _fiatCurrencyField.selectedFiatCurrency!,
        ),
        type: _selectedTransactionType!,
        cryptoExchange: _selectedCryptoExchange,
      );

      context.read<TransactionBloc>().add(AddTransaction(request));
      if (mounted) Navigator.pop(context);
      notificationService.success(context, 'Transaction added successfully');
    } catch (e) {
      notificationService.error(
          context, 'Failed to add transaction: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
