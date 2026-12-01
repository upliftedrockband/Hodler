import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/l10n/app_localizations.dart';

class FiatCurrencyAutocompleteField extends StatefulWidget {
  FiatCurrencyAutocompleteField({super.key});

  final ValueNotifier<FiatCurrency> _selection = ValueNotifier(
    FiatCurrency.usDollar,
  );

  FiatCurrency get selectedFiatCurrency => _selection.value;

  set selectedFiatCurrency(FiatCurrency value) => _selection.value = value;

  /// Lets the add/edit form react when the user picks another currency, so the
  /// autofilled market price can be refreshed for it.
  ValueListenable<FiatCurrency> get selectionListenable => _selection;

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
        return currency.shortName.toLowerCase().contains(query) ||
            currency.longName.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Autocomplete<FiatCurrency>(
      optionsBuilder: _searchCurrency,
      onSelected: _onCurrencySelected,
      initialValue: TextEditingValue(
        text: widget.selectedFiatCurrency.shortName,
      ),
      displayStringForOption: (FiatCurrency option) => option.displayText,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return Padding(
          padding: const EdgeInsets.all(10.0),
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: l10n.fiatCurrency,
              suffixIcon: const Icon(Icons.search),
              hintText: l10n.searchCurrencies,
            ),
            validator: (value) => null,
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
    FocusScope.of(context).unfocus();
  }

  FutureOr<Iterable<FiatCurrency>> _searchCurrency(TextEditingValue value) =>
      _filteredCurrencies.where(
        (x) =>
            x.shortName.toLowerCase().contains(value.text.toLowerCase()) ||
            x.longName.toLowerCase().contains(value.text.toLowerCase()),
      );
}
