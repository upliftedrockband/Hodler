import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/core/utils/global_constants.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/field_label.dart';
import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/transaction_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/presentation/crypto_exchange_autocomplete_field.dart';
import 'package:hodler/features/transactions/presentation/fiat_currency_autocomplete_field.dart';
import 'package:hodler/features/transactions/presentation/transaction_source_type_selector.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../domain/transaction_type.dart';
import 'money_input_field.dart';

class AddTransactionForm extends StatefulWidget {
  final TransactionInfoDto? transaction;
  final CryptoExchangeId? initialExchangeId;
  final TransactionSourceType? initialSourceType;
  List<dynamic> connectedWallets = [];

  AddTransactionForm({
    super.key,
    this.transaction,
    this.initialExchangeId,
    this.initialSourceType,
  });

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
  final _notesController = TextEditingController();
  final FiatCurrencyAutocompleteField _fiatCurrencyField =
      FiatCurrencyAutocompleteField();
  final CryptoExchangeAutocompleteField _cryptoExchangeField =
      CryptoExchangeAutocompleteField();
  DateTime _selectedDateTime = DateTime.now();
  TransactionType? _selectedTransactionType;
  TransactionSourceType? _selectedSourceType;
  bool _isSubmitting = false;
  bool _isFormValid = false;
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
    'notes': false,
  };

  bool get isEditMode => widget.transaction != null;

  bool get _hasUnsavedChanges =>
      !_isSubmitting && _dirtyFields.values.any((dirty) => dirty);

  Future<bool> _confirmDiscard(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.discardChangesTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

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
          CryptoExchangeId.values.firstWhere(
        (exchange) =>
            exchange.index.toString() == widget.transaction!.source?.identifier,
        orElse: () => CryptoExchangeId.unknown,
      );
      _selectedSourceType =
          widget.transaction!.source?.type == TransactionSourceType.wallet
              ? TransactionSourceType.wallet
              : TransactionSourceType.cryptoExchange;
      _walletNameController.text = widget.transaction!.source?.name ?? '';
      _walletIdController.text = widget.transaction!.source?.identifier ?? '';
      _notesController.text = widget.transaction!.notes ?? '';
    } else if (widget.initialSourceType != null) {
      _selectedSourceType = widget.initialSourceType;
      if (widget.initialExchangeId != null) {
        _cryptoExchangeField.selectedCryptoExchange = widget.initialExchangeId;
      }
      _dirtyFields['sourceType'] = true;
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
    _notesController.dispose();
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
      _isFormValid = _bitcoinAmountController.text.isNotEmpty &&
          double.tryParse(_bitcoinAmountController.text) != null &&
          (_selectedSourceType != null) &&
          (_selectedTransactionType != null) &&
          (_selectedSourceType == TransactionSourceType.cryptoExchange
              ? _fiatAmountController.text.isNotEmpty &&
                  double.tryParse(_fiatAmountController.text) != null
              : true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const fieldPadding = EdgeInsets.all(10.0);
    var viewTitle = isEditMode ? l10n.editTransaction : l10n.addTransaction;
    var actions = isEditMode
        ? [
            IconButton(
              tooltip: l10n.delete,
              icon: Icon(Icons.delete, color: AppThemes.negativeColor(context)),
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
      child: PopScope(
          canPop: !_hasUnsavedChanges,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            if (await _confirmDiscard(context) && context.mounted) {
              Navigator.of(context).pop();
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
                    FieldLabel(l10n.transactionDetails),
                    Padding(
                      padding: fieldPadding,
                      child: TextFormField(
                        controller: _dateTimeController,
                        readOnly: true,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: l10n.dateTime,
                          suffixIcon: IconButton(
                            tooltip: l10n.selectDate,
                            icon: const Icon(Icons.calendar_month),
                            onPressed: _pickDateTime,
                          ),
                        ),
                        onTap: () => _markDirty('dateTime'),
                        validator: (value) =>
                            !_dirtyFields['dateTime']! ? null : (null),
                      ),
                    ),
                    MoneyInputField(
                      controller: _bitcoinAmountController,
                      labelText: l10n.bitcoinAmount,
                      suffixIcon: const Icon(Icons.currency_bitcoin),
                      validationMessage: _dirtyFields['bitcoinAmount']!
                          ? l10n.howMuchBitcoin
                          : null,
                      onChanged: (value) {
                        _markDirty('bitcoinAmount');
                        _validateForm();
                      },
                    ),
                    FieldLabel(l10n.transactionSource),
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
                    if (_selectedSourceType ==
                        TransactionSourceType.wallet) ...[
                      _buildWalletFields(),
                    ] else if (_selectedSourceType ==
                        TransactionSourceType.cryptoExchange) ...[
                      _buildCryptoExchangeFields(),
                    ],
                    const SizedBox(height: 12),
                    Padding(
                      padding: fieldPadding,
                      child: TextFormField(
                        controller: _notesController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: 'Notes',
                          hintText: 'Optional notes...',
                        ),
                        onChanged: (value) => _markDirty('notes'),
                      ),
                    ),
                    const SizedBox(height: 30),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
          )),
    );
  }

  Widget _buildWalletFields() {
    final l10n = AppLocalizations.of(context)!;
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
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: l10n.walletNameOptional,
            ),
            onChanged: (value) {
              _markDirty('walletName');
              _validateForm();
            },
          ),
        ),
        if (widget.connectedWallets.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: DropdownButtonFormField<String>(
              initialValue: _walletIdController.text.isEmpty
                  ? null
                  : _walletIdController.text,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: l10n.connectedWalletOptional,
              ),
              items: widget.connectedWallets.map((wallet) {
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
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        _buildTransactionTypeSegmentedControl([
          TransactionType.buy,
          TransactionType.sell,
        ]),
        MoneyInputField(
          controller: _fiatAmountController,
          labelText: l10n.fiatAmount,
          suffixIcon: const Icon(Icons.attach_money),
          validationMessage:
              _dirtyFields['fiatAmount']! ? l10n.howMuchFiat : null,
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
          segments: allowedTypes
              .map(
                (type) => ButtonSegment(
                  value: type,
                  label: Text(
                    type.getLocalizedDisplayName(context),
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

  Widget _buildSubmitButton() {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isSubmitting || !_isFormValid ? null : _submitTransaction,
        icon: _isSubmitting
            ? const SizedBox.shrink()
            : Icon(isEditMode ? Icons.edit : Icons.add_chart_rounded),
        label: _isSubmitting
            ? const CircularProgressIndicator()
            : Text(isEditMode ? l10n.updateTransaction : l10n.addTransaction),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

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
                  _cryptoExchangeField.selectedCryptoExchange?.index.toString(),
              name: _cryptoExchangeField.selectedCryptoExchange?.value,
              type: TransactionSourceType.cryptoExchange,
            );
      final fiatAmount = isWalletTransaction
          ? FiatAmountDto(amount: 0, fiatCurrency: FiatCurrency.usDollar)
          : FiatAmountDto(
              amount: double.parse(_fiatAmountController.text),
              fiatCurrency: _fiatCurrencyField.selectedFiatCurrency,
            );
      final bitcoinAmount = double.parse(_bitcoinAmountController.text);
      final note = _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim();
      final request = isEditMode
          ? ModifyTransactionRequestDto(
              timestamp: _selectedDateTime,
              bitcoinAmount: bitcoinAmount,
              fiatAmount: fiatAmount,
              type: _selectedTransactionType!,
              transactionSource: transactionSource,
              note: note,
            )
          : AddTransactionRequestDto(
              timestamp: _selectedDateTime,
              bitcoinAmount: bitcoinAmount,
              fiatAmount: fiatAmount,
              type: _selectedTransactionType!,
              transactionSource: transactionSource,
              note: note,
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
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTransaction),
        content: Text(l10n.deleteTransactionConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppThemes.negativeColor(context),
            ),
            child: Text(l10n.delete),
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

extension on TransactionType {
  String getLocalizedDisplayName(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (this) {
      case TransactionType.buy:
        return l10n.buy;
      case TransactionType.sell:
        return l10n.sell;
      case TransactionType.sent:
        return l10n.sent;
      case TransactionType.received:
        return l10n.received;
      case TransactionType.unknown:
        throw UnimplementedError();
    }
  }
}
