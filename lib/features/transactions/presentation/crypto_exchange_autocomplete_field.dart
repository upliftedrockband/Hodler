import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';
import 'package:hodler/l10n/app_localizations.dart';

class CryptoExchangeAutocompleteField extends StatefulWidget {
  CryptoExchangeAutocompleteField({super.key});

  CryptoExchangeId? selectedCryptoExchange;

  @override
  State<CryptoExchangeAutocompleteField> createState() =>
      _CryptoExchangeAutocompleteFieldState();
}

class _CryptoExchangeAutocompleteFieldState
    extends State<CryptoExchangeAutocompleteField> {
  List<CryptoExchangeId> _filteredExchanges =
      CryptoExchangeId.values.skip(1).toList();
  final TextEditingController _cryptoExchangeSearchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _cryptoExchangeSearchController.addListener(_filterExchanges);
  }

  void _filterExchanges() {
    final query = _cryptoExchangeSearchController.text.toLowerCase();
    setState(() {
      _filteredExchanges = CryptoExchangeId.values.skip(1).where(
        (currency) {
          return currency.value.toLowerCase().contains(query) ||
              currency.name.toLowerCase().contains(query);
        },
      ).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Autocomplete<CryptoExchangeId>(
      optionsBuilder: _searchCryptoExchange,
      onSelected: _onCurrencySelected,
      displayStringForOption: (CryptoExchangeId option) => option.value,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        if (widget.selectedCryptoExchange != null && controller.text.isEmpty) {
          controller.text = widget.selectedCryptoExchange!.value;
        }
        return Padding(
          padding: const EdgeInsets.all(10.0),
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            readOnly: widget.selectedCryptoExchange != null,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: l10n.exchange,
              suffixIcon: widget.selectedCryptoExchange != null
                  ? const Icon(Icons.lock)
                  : const Icon(Icons.search),
              hintText: l10n.optional,
            ),
          ),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: (options.length > 3 ? 3 : options.length) * 50.0,
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final currency = options.elementAt(index);
                  return ListTile(
                    title: Text(currency.value),
                    onTap: () => onSelected(currency),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _onCurrencySelected(CryptoExchangeId exchangeName) {
    setState(() {
      widget.selectedCryptoExchange = exchangeName;
    });
    FocusScope.of(context).unfocus();
  }

  FutureOr<Iterable<CryptoExchangeId>> _searchCryptoExchange(
          TextEditingValue value) =>
      _filteredExchanges.where((x) =>
          x.value.toLowerCase().contains(value.text.toLowerCase()) ||
          x.name.toLowerCase().contains(value.text.toLowerCase()));
}
