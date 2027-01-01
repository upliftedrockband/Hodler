import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/global_constants.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/field_label.dart';
import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/data/transaction_service.dart';
import 'package:hodler/features/transactions/domain/transaction_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_error_messages.dart';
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
  final List<dynamic> connectedWallets;

  /// Optional override for tests; production resolves the shared singleton.
  final TransactionService? transactionService;

  const AddTransactionForm({
    super.key,
    this.transaction,
    this.initialExchangeId,
    this.initialSourceType,
    this.connectedWallets = const [],
    this.transactionService,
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
  String? _submitError;
  bool _slowRequest = false;
  Timer? _slowTimer;
  TransactionService? _resolvedTransactionService;
  late final ValueListenable<FiatCurrency> _fiatCurrencySelection;
  final Map<String, FiatAmountDto> _marketPriceCache = {};
  FiatAmountDto? _marketPrice;
  int _priceRequestToken = 0;
  bool _fiatAmountManuallyEdited = false;
  Timer? _marketPriceDebounce;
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

  TransactionService get _transactionService =>
      widget.transactionService ??
      (_resolvedTransactionService ??= getIt<TransactionService>());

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
      _fiatAmountController.text = widget.transaction!.fiatAmount.amount
          .toString();
      _fiatCurrencyField.selectedFiatCurrency =
          widget.transaction!.fiatAmount.fiatCurrency;
      _cryptoExchangeField.selectedCryptoExchange = CryptoExchangeId.values
          .firstWhere(
            (exchange) =>
                exchange.index.toString() ==
                widget.transaction!.source?.identifier,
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
    _fiatCurrencySelection = _fiatCurrencyField.selectionListenable;
    _fiatCurrencySelection.addListener(_onFiatCurrencyChanged);
    _updateDateTimeController();
    _validateForm();
  }

  @override
  void dispose() {
    _fiatCurrencySelection.removeListener(_onFiatCurrencyChanged);
    _marketPriceDebounce?.cancel();
    _slowTimer?.cancel();
    _dateTimeController.dispose();
    _bitcoinAmountController.dispose();
    _fiatAmountController.dispose();
    _walletNameController.dispose();
    _walletIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _updateDateTimeController() {
    _dateTimeController.text = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(_selectedDateTime);
  }

  void _markDirty(String field) {
    setState(() {
      _dirtyFields[field] = true;
    });
  }

  void _onFiatCurrencyChanged() {
    _markDirty('fiatCurrency');
    _marketPriceDebounce?.cancel();
    unawaited(_refreshMarketPrice());
  }

  String _marketPriceKey(DateTime date, FiatCurrency currency) =>
      '${DateUtils.dateOnly(date).toIso8601String()}|${currency.value}';

  String get _currentMarketPriceKey => _marketPriceKey(
    _selectedDateTime,
    _fiatCurrencyField.selectedFiatCurrency,
  );

  /// Fetches the market price for the selected day and currency, then fills the
  /// fiat amount when the user has not typed one. A failed lookup is silent:
  /// the form keeps working with whatever the user entered.
  Future<void> _refreshMarketPrice() async {
    final currency = _fiatCurrencyField.selectedFiatCurrency;
    final date = DateUtils.dateOnly(_selectedDateTime);
    final key = _marketPriceKey(date, currency);
    if (_applyCachedMarketPrice(key)) return;

    final token = ++_priceRequestToken;
    final result = await _transactionService.getBitcoinPriceAtDate(
      date: date,
      fiatCurrency: currency,
    );
    if (!mounted || token != _priceRequestToken) return;

    result.fold((price) => _marketPriceCache[key] = price, (_) {});
    _applyCachedMarketPrice(key);
  }

  /// Applies the cached per-bitcoin price to the fiat amount. It is only used
  /// while the source is a crypto exchange and the user has not edited the fiat
  /// amount, so a hand-entered purchase price is never overwritten.
  bool _applyCachedMarketPrice(String key) {
    if (key != _currentMarketPriceKey) return false;

    final price = _marketPriceCache[key];
    if (price == null) return false;

    final btcAmount = parseDecimalAmount(_bitcoinAmountController.text);
    final canFillFiatAmount =
        !_fiatAmountManuallyEdited &&
        _selectedSourceType == TransactionSourceType.cryptoExchange &&
        btcAmount != null &&
        btcAmount > 0;

    if (canFillFiatAmount) {
      _fiatAmountController.text = _formatFiatInput(btcAmount * price.amount);
    }
    _marketPrice = price;
    _validateForm();

    return canFillFiatAmount;
  }

  void _onBitcoinAmountChanged() {
    if (_fiatAmountManuallyEdited) return;

    // A cached price fills the amount instantly. Without one, wait for the
    // typing to settle so the lookup is not repeated for every keystroke; this
    // also covers the common case where the date is left at "now".
    _marketPriceDebounce?.cancel();
    if (_applyCachedMarketPrice(_currentMarketPriceKey)) return;

    final btcAmount = parseDecimalAmount(_bitcoinAmountController.text);
    final shouldLookUpPrice =
        _selectedSourceType == TransactionSourceType.cryptoExchange &&
        btcAmount != null &&
        btcAmount > 0;
    if (!shouldLookUpPrice) return;

    _marketPriceDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted || _fiatAmountManuallyEdited) return;
      unawaited(_refreshMarketPrice());
    });
  }

  String _formatFiatInput(double amount) {
    final fixed = amount.toStringAsFixed(2);
    return fixed.endsWith('.00') ? fixed.substring(0, fixed.length - 3) : fixed;
  }

  void _validateForm() {
    setState(() {
      _isFormValid =
          _bitcoinAmountController.text.isNotEmpty &&
          parseDecimalAmount(_bitcoinAmountController.text) != null &&
          (_selectedSourceType != null) &&
          (_selectedTransactionType != null) &&
          (_selectedSourceType == TransactionSourceType.cryptoExchange
              ? _fiatAmountController.text.isNotEmpty &&
                    parseDecimalAmount(_fiatAmountController.text) != null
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
              onPressed: _showDeleteConfirmation,
            ),
          ]
        : null;
    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (await _confirmDiscard(context) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(viewTitle), actions: actions),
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
                    _onBitcoinAmountChanged();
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
                    _marketPriceDebounce?.cancel();
                    if (type == TransactionSourceType.cryptoExchange) {
                      unawaited(_refreshMarketPrice());
                    }
                  },
                ),
                if (_selectedSourceType == TransactionSourceType.wallet) ...[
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
                      labelText: l10n.notes,
                      hintText: l10n.optionalNotesHint,
                    ),
                    onChanged: (value) => _markDirty('notes'),
                  ),
                ),
                const SizedBox(height: 30),
                _buildSubmitError(),
                _buildSubmitButton(),
                _buildSlowHint(),
              ],
            ),
          ),
        ),
      ),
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
          validationMessage: _dirtyFields['fiatAmount']!
              ? l10n.howMuchFiat
              : null,
          onChanged: (value) {
            _fiatAmountManuallyEdited = true;
            _markDirty('fiatAmount');
            _validateForm();
          },
        ),
        _buildMarketPriceHint(),
        _fiatCurrencyField,
        _cryptoExchangeField,
      ],
    );
  }

  Widget _buildMarketPriceHint() {
    final price = _marketPrice;
    if (price == null ||
        price.fiatCurrency != _fiatCurrencyField.selectedFiatCurrency) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        '${l10n.marketPrice}: $price',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildTransactionTypeSegmentedControl(
    List<TransactionType> allowedTypes,
  ) {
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
                  label: Text(type.getLocalizedDisplayName(context)),
                ),
              )
              .toList(),
          selected: _selectedTransactionType != null
              ? {_selectedTransactionType!}
              : {},
          onSelectionChanged: (Set<TransactionType> selection) {
            setState(() {
              _selectedTransactionType = selection.isNotEmpty
                  ? selection.first
                  : null;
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
    final isBusy = _isSubmitting;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isBusy || !_isFormValid ? null : _submitTransaction,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isBusy)
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  // The primary button's foreground is on-accent (black); the
                  // spinner inherits it so it stays legible on Bitcoin orange.
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              )
            else
              Icon(isEditMode ? Icons.edit : Icons.add_chart_rounded),
            const SizedBox(width: 10),
            Text(
              isBusy
                  ? l10n.savingTransaction
                  : isEditMode
                  ? l10n.updateTransaction
                  : l10n.addTransaction,
            ),
          ],
        ),
      ),
    );
  }

  /// Inline, non-blocking explanation of why the last save did not finish.
  /// The form keeps every entered value, so retrying costs one tap.
  Widget _buildSubmitError() {
    final message = _submitError;
    if (message == null) return const SizedBox.shrink();
    final negativeColor = AppThemes.negativeColor(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: negativeColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: negativeColor.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline_rounded, size: 20, color: negativeColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: negativeColor,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A save that runs long is not silence: tell the user the server is still
  /// working instead of leaving a spinner with no explanation.
  Widget _buildSlowHint() {
    if (!_isSubmitting || !_slowRequest) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        AppLocalizations.of(context)!.transactionSaveSlow,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
    if (!mounted) return;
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
        // The market price is per day, so a new date means a new price.
        _marketPriceDebounce?.cancel();
        unawaited(_refreshMarketPrice());
      }
    }
  }

  Future<void> _submitTransaction() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    var isWalletTransaction =
        _selectedSourceType == TransactionSourceType.wallet;
    final transactionSource = isWalletTransaction
        ? TransactionSourceDto(
            identifier: _walletIdController.text,
            name: _walletNameController.text,
            type: TransactionSourceType.wallet,
          )
        : TransactionSourceDto(
            identifier: _cryptoExchangeField.selectedCryptoExchange?.index
                .toString(),
            name: _cryptoExchangeField.selectedCryptoExchange?.value,
            type: TransactionSourceType.cryptoExchange,
          );
    final fiatAmount = isWalletTransaction
        ? const FiatAmountDto(amount: 0, fiatCurrency: FiatCurrency.usDollar)
        : FiatAmountDto(
            amount: parseDecimalAmount(_fiatAmountController.text)!,
            fiatCurrency: _fiatCurrencyField.selectedFiatCurrency,
          );
    final bitcoinAmount = parseDecimalAmount(_bitcoinAmountController.text)!;
    final note = _notesController.text.trim().isEmpty
        ? null
        : _notesController.text.trim();

    final bloc = context.read<TransactionBloc>();
    // Subscribe before dispatching so the result cannot be missed, then keep
    // the form open until the API answers. Popping first (the old behaviour)
    // threw away the user's input on every slow or failed save.
    final settled = bloc.stream.firstWhere(
      (state) =>
          state is TransactionAdded ||
          state is TransactionUpdated ||
          state is TransactionError,
    );

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _submitError = null;
      _slowRequest = false;
    });
    _slowTimer?.cancel();
    _slowTimer = Timer(const Duration(seconds: 8), () {
      if (mounted && _isSubmitting) setState(() => _slowRequest = true);
    });

    if (isEditMode) {
      bloc.add(
        UpdateTransaction(
          widget.transaction!.id,
          ModifyTransactionRequestDto(
            timestamp: _selectedDateTime,
            bitcoinAmount: bitcoinAmount,
            fiatAmount: fiatAmount,
            type: _selectedTransactionType!,
            transactionSource: transactionSource,
            note: note,
          ),
        ),
      );
    } else {
      bloc.add(
        AddTransaction(
          AddTransactionRequestDto(
            timestamp: _selectedDateTime,
            bitcoinAmount: bitcoinAmount,
            fiatAmount: fiatAmount,
            type: _selectedTransactionType!,
            transactionSource: transactionSource,
            note: note,
          ),
        ),
      );
    }

    TransactionState? outcome;
    try {
      // The Dio receive timeout normally settles the request first. This is a
      // last-resort bound so the button can never spin forever.
      outcome = await settled.timeout(const Duration(seconds: 45));
    } on TimeoutException {
      outcome = null;
    } catch (_) {
      // The bloc was closed while the form was waiting.
      outcome = null;
    }

    _slowTimer?.cancel();
    if (!mounted) return;

    if (outcome is TransactionAdded || outcome is TransactionUpdated) {
      Navigator.of(context).pop();
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isSubmitting = false;
      _slowRequest = false;
      _submitError = outcome is TransactionError
          ? localizedTransactionError(l10n, outcome.message)
          : l10n.transactionSaveTimedOut;
    });
  }

  Future<void> _showDeleteConfirmation() async {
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
      context.read<TransactionBloc>().add(
        DeleteTransaction(widget.transaction!),
      );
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
