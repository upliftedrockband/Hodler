import 'dart:async';

import 'package:flutter/material.dart';
import 'package:identity_demo/features/settings/domain/crypto_exchange_names.dart';

class CryptoExchangeAutocompleteField extends StatefulWidget {
  CryptoExchangeAutocompleteField({super.key});

  CryptoExchangeNames? selectedCryptoExchange;

  @override
  State<CryptoExchangeAutocompleteField> createState() =>
      _CryptoExchangeAutocompleteFieldState();
}

class _CryptoExchangeAutocompleteFieldState
    extends State<CryptoExchangeAutocompleteField> {
  List<CryptoExchangeNames> _filteredExchanges =
      CryptoExchangeNames.values.skip(1).toList();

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
      _filteredExchanges = CryptoExchangeNames.values.skip(1).where(
        (currency) {
          return currency.value.toLowerCase().contains(query) ||
              currency.name.toLowerCase().contains(query);
        },
      ).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<CryptoExchangeNames>(
      optionsBuilder: _searchCryptoExchange,
      onSelected: _onCurrencySelected,
      displayStringForOption: (CryptoExchangeNames option) => option.value,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return Padding(
          padding: const EdgeInsets.all(10.0),
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: 'Crypto Exchange',
              suffixIcon: const Icon(Icons.search),
              hintText: 'Optional',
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
                maxHeight: (options.length > 3 ? 3 : options.length) *
                    50.0, // Adjust height dynamically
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

  void _onCurrencySelected(CryptoExchangeNames exchangeName) {
    setState(() {
      widget.selectedCryptoExchange = exchangeName;
    });

    FocusScope.of(context).unfocus();
  }

  FutureOr<Iterable<CryptoExchangeNames>> _searchCryptoExchange(
          TextEditingValue value) =>
      _filteredExchanges.where((x) =>
          x.value.toLowerCase().contains(value.text.toLowerCase()) ||
          x.name.toLowerCase().contains(value.text.toLowerCase()));
}
