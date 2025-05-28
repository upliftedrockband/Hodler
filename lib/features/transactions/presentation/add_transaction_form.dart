import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/models/fiat_amount_dto.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:identity_demo/core/models/transaction_source_dto.dart';
import 'package:identity_demo/core/utils/global_constants.dart';
import 'package:identity_demo/features/settings/domain/crypto_exchange_names.dart';
import 'package:identity_demo/features/transactions/application/transaction_bloc.dart';
import 'package:identity_demo/features/transactions/domain/transaction_dto.dart';
import 'package:identity_demo/features/transactions/domain/transaction_info_dto.dart';
import 'package:identity_demo/features/transactions/presentation/crpto_exchange_autocomplete_field.dart';
import 'package:identity_demo/features/transactions/presentation/fiat_currency_autocomplete_field.dart';
import 'package:identity_demo/features/transactions/presentation/transaction_source_type_selector.dart';
import 'package:intl/intl.dart';

import '../domain/transaction_type.dart';
import 'money_input_field.dart';

class AddTransactionForm extends StatefulWidget {
  final TransactionInfoDto? transaction;

  const AddTransactionForm({super.key, this.transaction});

  @override
  State<AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<AddTransactionForm> {
  final _formKey = GlobalKey<FormState>();
  final _dateTimeController = TextEditingController();
  final _bitcoinAmountController = TextEditingController();
  final _fiatAmountController = TextEditingController();
  final _walletNameController = TextEditingController();
  final _walletIdController = TextEditingController();

  final FiatCurrencyAutocompleteField _fiatCurrencyField =
      FiatCurrencyAutocompleteField();

  final CryptoExchangeAutocompleteField _cryptoExchangeField =
      CryptoExchangeAutocompleteField();

  DateTime _selectedDateTime = DateTime.now();
  TransactionType? _selectedTransactionType;
  TransactionSourceType? _selectedSourceType;
  bool _isSubmitting = false;
  bool _isFormValid = false;

  // Track dirty state for each field
  final Map<String, bool> _dirtyFields = {
    'dateTime': false,
    'bitcoinAmount': false,
    'fiatAmount': false,
    'transactionType': false,
    'sourceType': false,
    'fiatCurrency': false,
    'cryptoExchange': false,
    'walletName': false,
    'walletId': false,
  };

  get isEditMode => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _selectedDateTime = widget.transaction!.timestamp;
      _selectedTransactionType = widget.transaction!.type;
      _bitcoinAmountController.text = widget.transaction!.btcAmount.toString();
      _fiatAmountController.text =
          widget.transaction!.fiatAmount.amount.toString();
      _fiatCurrencyField.selectedFiatCurrency =
          widget.transaction!.fiatAmount.fiatCurrency;

      _cryptoExchangeField.selectedCryptoExchange =
          CryptoExchangeNames.values.firstWhere(
        (exchange) => exchange.value == widget.transaction!.source?.identifier,
        orElse: () => CryptoExchangeNames.unknown,
      );

      _selectedSourceType =
          widget.transaction!.source?.type == TransactionSourceType.wallet
              ? TransactionSourceType.wallet
              : TransactionSourceType.cryptoExchange;
    }
    _updateDateTimeController();
    _validateForm();
  }

  @override
  void dispose() {
    _dateTimeController.dispose();
    _bitcoinAmountController.dispose();
    _fiatAmountController.dispose();
    _walletNameController.dispose();
    _walletIdController.dispose();
    super.dispose();
  }

  void _updateDateTimeController() {
    _dateTimeController.text =
        DateFormat('yyyy-MM-dd HH:mm').format(_selectedDateTime);
  }

  void _markDirty(String field) {
    setState(() {
      _dirtyFields[field] = true;
    });
  }

  void _validateForm() {
    setState(() {
      _isFormValid = _selectedDateTime != null &&
          _bitcoinAmountController.text.isNotEmpty &&
          double.tryParse(_bitcoinAmountController.text) != null &&
          (_selectedSourceType != null) &&
          (_selectedTransactionType != null) &&
          (_selectedSourceType == TransactionSourceType.cryptoExchange
              ? _fiatAmountController.text.isNotEmpty &&
                  double.tryParse(_fiatAmountController.text) != null &&
                  _fiatCurrencyField.selectedFiatCurrency != null
              : true);
    });
  }

  @override
  Widget build(BuildContext context) {
    const fieldPadding = EdgeInsets.all(10.0);

    var viewTitle = isEditMode ? 'Edit Transaction' : 'Add Transaction';

    var actions = isEditMode
        ? [
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _showDeleteConfirmation(context),
            ),
          ]
        : null;

    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(viewTitle),
          actions: actions,
        ),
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
                    controller: _dateTimeController,
                    readOnly: true,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: 'Date & Time',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_month),
                        onPressed: _pickDateTime,
                      ),
                    ),
                    onTap: () => _markDirty('dateTime'),
                    validator: (value) => !_dirtyFields['dateTime']!
                        ? null
                        : (_selectedDateTime == null
                            ? 'When did you buy/sell?'
                            : null),
                  ),
                ),
                MoneyInputField(
                  controller: _bitcoinAmountController,
                  labelText: 'Bitcoin Amount',
                  suffixIcon: const Icon(Icons.currency_bitcoin),
                  validationMessage: _dirtyFields['bitcoinAmount']!
                      ? 'How much bitcoin?'
                      : null,
                  onChanged: (value) {
                    _markDirty('bitcoinAmount');
                    _validateForm();
                  },
                ),
                _buildSectionHeader('Transaction Source'),
                TransactionSourceTypeSelector(
                  selectedType: _selectedSourceType,
                  onTypeSelected: (type) {
                    setState(() {
                      _selectedSourceType = type;
                      _selectedTransactionType = null;
                      _markDirty('sourceType');
                      _validateForm();
                    });
                  },
                ),
                if (_selectedSourceType == TransactionSourceType.wallet) ...[
                  _buildWalletFields(),
                ] else if (_selectedSourceType ==
                    TransactionSourceType.cryptoExchange) ...[
                  _buildCryptoExchangeFields(),
                ],
                const SizedBox(height: 30),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWalletFields() {
    // TODO: Add connected wallets from API
    var connectedWallets = [];

    return Column(
      children: [
        _buildTransactionTypeSegmentedControl([
          TransactionType.sent,
          TransactionType.received,
        ]),
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: TextFormField(
            controller: _walletNameController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Wallet Name (Optional)',
            ),
            onChanged: (value) {
              _markDirty('walletName');
              _validateForm();
            },
          ),
        ),
        if (connectedWallets.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: DropdownButtonFormField<String>(
              value: _walletIdController.text.isEmpty
                  ? null
                  : _walletIdController.text,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Connected Wallet (Optional)',
              ),
              items: connectedWallets.map((wallet) {
                return DropdownMenuItem<String>(
                  value: wallet.id,
                  child: Text(wallet.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _walletIdController.text = value ?? '';
                  _validateForm();
                });
              },
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: DropdownButtonFormField<String>(
            value: _walletIdController.text.isEmpty
                ? null
                : _walletIdController.text,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Connected Wallet',
            ),
            items: connectedWallets.map((wallet) {
              return DropdownMenuItem<String>(
                value: wallet.id,
                child: Text(wallet.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _walletIdController.text = value ?? '';
                _validateForm();
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCryptoExchangeFields() {
    return Column(
      children: [
        _buildTransactionTypeSegmentedControl([
          TransactionType.buy,
          TransactionType.sell,
        ]),
        MoneyInputField(
          controller: _fiatAmountController,
          labelText: 'Fiat Amount',
          suffixIcon: const Icon(Icons.attach_money),
          validationMessage:
              _dirtyFields['fiatAmount']! ? 'How much fiat?' : null,
          onChanged: (value) {
            _markDirty('fiatAmount');
            _validateForm();
          },
        ),
        _fiatCurrencyField,
        _cryptoExchangeField,
      ],
    );
  }

  Widget _buildSectionHeader(String text) => Padding(
        padding: EdgeInsets.all(10.0),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );

  Widget _buildTransactionTypeSegmentedControl(
      List<TransactionType> allowedTypes) {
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
          emptySelectionAllowed: true,
          style: SegmentedButton.styleFrom(
            backgroundColor: theme.colorScheme.surface,
            selectedBackgroundColor: theme.colorScheme.secondary,
          ),
          segments: allowedTypes
              .map(
                (type) => ButtonSegment(
                  value: type,
                  label: Text(
                    type.label,
                    style: optionTextStyle,
                  ),
                ),
              )
              .toList(),
          selected: _selectedTransactionType != null
              ? {_selectedTransactionType!}
              : {},
          onSelectionChanged: (Set<TransactionType> selection) {
            setState(() {
              _selectedTransactionType =
                  selection.isNotEmpty ? selection.first : null;
              _markDirty('transactionType');
              _validateForm();
            });
          },
        ),
      ),
    );
  }

  Widget _buildSubmitButton() => SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _isSubmitting || !_isFormValid ? null : _submitTransaction,
          icon: _isSubmitting
              ? const SizedBox.shrink()
              : Icon(isEditMode ? Icons.edit : Icons.add_chart_rounded),
          label: _isSubmitting
              ? const CircularProgressIndicator()
              : Text(isEditMode ? 'Update Transaction' : 'Add Transaction'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      );

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: GlobalConstants.bitcoinWhitePaperPublicationDate,
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
      );

      if (pickedTime != null) {
        setState(() {
          _selectedDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
          _updateDateTimeController();
          _validateForm();
        });
      }
    }
  }

  Future<void> _submitTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      var isWalletTransaction =
          _selectedSourceType == TransactionSourceType.wallet;

      final transactionSource = isWalletTransaction
          ? TransactionSourceDto(
              identifier: _walletIdController.text,
              name: _walletNameController.text,
              type: TransactionSourceType.wallet,
            )
          : TransactionSourceDto(
              identifier:
                  _cryptoExchangeField.selectedCryptoExchange?.toString(),
              name: _cryptoExchangeField.selectedCryptoExchange?.name,
              type: TransactionSourceType.cryptoExchange,
            );

      final fiatAmount = isWalletTransaction
          ? FiatAmountDto(amount: 0, fiatCurrency: FiatCurrency.usDollar)
          : FiatAmountDto(
              amount: double.parse(_fiatAmountController.text),
              fiatCurrency: _fiatCurrencyField.selectedFiatCurrency!,
            );

      final bitcoinAmount = double.parse(_bitcoinAmountController.text);
      final request = isEditMode
          ? ModifyTransactionRequestDto(
              timestamp: _selectedDateTime,
              bitcoinAmount: bitcoinAmount,
              fiatAmount: fiatAmount,
              type: _selectedTransactionType!,
              transactionSource: transactionSource,
            )
          : AddTransactionRequestDto(
              timestamp: _selectedDateTime,
              bitcoinAmount: bitcoinAmount,
              fiatAmount: fiatAmount,
              type: _selectedTransactionType!,
              transactionSource: transactionSource,
            );

      if (isEditMode) {
        context.read<TransactionBloc>().add(
              UpdateTransaction(
                widget.transaction!.id,
                request as ModifyTransactionRequestDto,
              ),
            );
      } else {
        context.read<TransactionBloc>().add(
              AddTransaction(
                request as AddTransactionRequestDto,
              ),
            );
      }

      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _showDeleteConfirmation(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content:
            const Text('Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context
          .read<TransactionBloc>()
          .add(DeleteTransaction(widget.transaction!));
      Navigator.pop(context);
    }
  }
}
