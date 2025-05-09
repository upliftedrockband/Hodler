import 'dart:async';

import 'package:flutter/material.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';

class FiatCurrencyAutocompleteField extends StatefulWidget {
  FiatCurrencyAutocompleteField({super.key});

  late FiatCurrency? selectedFiatCurrency;

  @override
  State<FiatCurrencyAutocompleteField> createState() =>
      _FiatCurrencyAutocompleteFieldState();
}

class _FiatCurrencyAutocompleteFieldState
    extends State<FiatCurrencyAutocompleteField> {
  List<FiatCurrency> _filteredCurrencies = FiatCurrency.values.skip(1).toList();

  final TextEditingController _currencySearchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _currencySearchController.addListener(_filterCurrencies);
  }

  void _filterCurrencies() {
    final query = _currencySearchController.text.toLowerCase();
    setState(() {
      _filteredCurrencies = FiatCurrency.values.skip(1).where((currency) {
        return currency.value.toLowerCase().contains(query) ||
            currency.name.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<FiatCurrency>(
      optionsBuilder: _searchCurrency,
      onSelected: _onCurrencySelected,
      displayStringForOption: (FiatCurrency option) => option.displayText,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return Padding(
          padding: const EdgeInsets.all(10.0),
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: 'Fiat Currency',
              suffixIcon: const Icon(Icons.search),
              hintText: 'Search currency...',
            ),
            onChanged: (String value) {
              if (value.isEmpty || widget.selectedFiatCurrency != null) {
                setState(() {
                  widget.selectedFiatCurrency = null; // Reset selection
                });
              }
            },
            validator: (value) => widget.selectedFiatCurrency == null
                ? 'start typing for the currency'
                : null,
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
                    title: Text(currency.displayText),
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

  void _onCurrencySelected(FiatCurrency currency) {
    setState(() {
      widget.selectedFiatCurrency = currency;
    });

    FocusScope.of(context).unfocus(); // Unfocus the field
  }

  FutureOr<Iterable<FiatCurrency>> _searchCurrency(TextEditingValue value) =>
      _filteredCurrencies.where((x) =>
          x.value.toLowerCase().contains(value.text.toLowerCase()) ||
          x.name.toLowerCase().contains(value.text.toLowerCase()));
}
