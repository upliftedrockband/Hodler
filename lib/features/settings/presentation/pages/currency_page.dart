import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/l10n/app_localizations.dart';
import '../../../../core/models/fiat_currency.dart';
import '../../application/settings_bloc.dart';
import '../../application/settings_event.dart';
import '../../application/settings_state.dart';

class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  String _selectedCurrency = 'USD';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Map of supported currencies matching FiatCurrency enum
  List<Map<String, dynamic>> get _currencies {
    return [
      {
        'fiatCurrency': FiatCurrency.usDollar,
        'code': 'USD',
        'name': FiatCurrency.usDollar.name,
        'symbol': FiatCurrency.usDollar.symbol,
        'flag': '🇺🇸'
      },
      {
        'fiatCurrency': FiatCurrency.euro,
        'code': 'EUR',
        'name': FiatCurrency.euro.name,
        'symbol': FiatCurrency.euro.symbol,
        'flag': '🇪🇺'
      },
      {
        'fiatCurrency': FiatCurrency.britishPound,
        'code': 'GBP',
        'name': FiatCurrency.britishPound.name,
        'symbol': FiatCurrency.britishPound.symbol,
        'flag': '🇬🇧'
      },
      {
        'fiatCurrency': FiatCurrency.swissFranc,
        'code': 'CHF',
        'name': FiatCurrency.swissFranc.name,
        'symbol': FiatCurrency.swissFranc.symbol,
        'flag': '🇨🇭'
      },
      {
        'fiatCurrency': FiatCurrency.turkishLira,
        'code': 'TRY',
        'name': FiatCurrency.turkishLira.name,
        'symbol': FiatCurrency.turkishLira.symbol,
        'flag': '🇹🇷'
      },
      {
        'fiatCurrency': FiatCurrency.polishZloty,
        'code': 'PLN',
        'name': FiatCurrency.polishZloty.name,
        'symbol': FiatCurrency.polishZloty.symbol,
        'flag': '🇵🇱'
      },
      {
        'fiatCurrency': FiatCurrency.hungarianForint,
        'code': 'HUF',
        'name': FiatCurrency.hungarianForint.name,
        'symbol': FiatCurrency.hungarianForint.symbol,
        'flag': '🇭🇺'
      },
      {
        'fiatCurrency': FiatCurrency.czechKoruna,
        'code': 'CZK',
        'name': FiatCurrency.czechKoruna.name,
        'symbol': FiatCurrency.czechKoruna.symbol,
        'flag': '🇨🇿'
      },
      {
        'fiatCurrency': FiatCurrency.swedishKrona,
        'code': 'SEK',
        'name': FiatCurrency.swedishKrona.name,
        'symbol': FiatCurrency.swedishKrona.symbol,
        'flag': '🇸🇪'
      },
      {
        'fiatCurrency': FiatCurrency.danishKrone,
        'code': 'DKK',
        'name': FiatCurrency.danishKrone.name,
        'symbol': FiatCurrency.danishKrone.symbol,
        'flag': '🇩🇰'
      },
    ];
  }

  List<Map<String, dynamic>> get _filteredCurrencies {
    if (_searchQuery.isEmpty) {
      return _currencies;
    }
    return _currencies.where((currency) {
      final name = currency['name']!.toLowerCase();
      final code = currency['code']!.toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || code.contains(query);
    }).toList();
  }

  FiatCurrency _getCurrencyEnumFromCode(String code) {
    switch (code) {
      case 'EUR':
        return FiatCurrency.euro;
      case 'USD':
        return FiatCurrency.usDollar;
      case 'CHF':
        return FiatCurrency.swissFranc;
      case 'GBP':
        return FiatCurrency.britishPound;
      case 'TRY':
        return FiatCurrency.turkishLira;
      case 'PLN':
        return FiatCurrency.polishZloty;
      case 'HUF':
        return FiatCurrency.hungarianForint;
      case 'CZK':
        return FiatCurrency.czechKoruna;
      case 'SEK':
        return FiatCurrency.swedishKrona;
      case 'DKK':
        return FiatCurrency.danishKrone;
      default:
        return FiatCurrency.usDollar;
    }
  }

  String _getLocalizedErrorMessage(BuildContext context, String errorKey) {
    final l10n = AppLocalizations.of(context)!;
    // Check if the error message is a known localization key
    if (errorKey == SettingsErrorKeys.serviceNotAvailable) {
      return l10n.settingsServiceNotAvailable;
    }
    // Otherwise, use the generic error message wrapper
    return l10n.error(errorKey);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (context) => getIt<SettingsBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.displayCurrency),
        ),
        body: BlocListener<SettingsBloc, SettingsState>(
          listener: (context, state) {
            if (state is DisplayCurrencyChanged) {
              // Only show notification and navigate back if currency was actually changed
              if (state.wasChanged) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.currencyUpdated)),
                );
                Navigator.pop(context);
              }
            } else if (state is SettingsError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_getLocalizedErrorMessage(context, state.message)),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            }
          },
          child: BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              final isLoading = state is SettingsLoading;

              return Column(
                children: [
                  Padding(
                    padding: context.insets.hLg.copyWith(
                      top: context.spacing.md,
                      bottom: context.spacing.md,
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: l10n.searchCurrencies,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  setState(() {
                                    _searchController.clear();
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(context.radii.md),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(context.radii.md),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(context.radii.md),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                  ),
                  if (isLoading)
                    const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else
                    Expanded(
                      child: _filteredCurrencies.isEmpty
                          ? Center(
                              child: Text(
                                l10n.noCurrenciesFound,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSecondary,
                                    ),
                              ),
                            )
                          : ListView.separated(
                              padding: context.insets.hLg.copyWith(
                                bottom: context.spacing.lg,
                              ),
                              itemCount: _filteredCurrencies.length,
                              separatorBuilder: (context, index) => Gaps.gap8,
                              itemBuilder: (context, index) {
                                final currency = _filteredCurrencies[index];
                                final isSelected =
                                    _selectedCurrency == currency['code'];

                                return InkWell(
                                  onTap: isLoading
                                      ? null
                                      : () {
                                          setState(() {
                                            _selectedCurrency =
                                                currency['code']!;
                                          });

                                          // Dispatch the change display currency event
                                          final fiatCurrency =
                                              _getCurrencyEnumFromCode(
                                                  currency['code']!);
                                          context.read<SettingsBloc>().add(
                                                ChangeDisplayCurrency(
                                                    currency: fiatCurrency),
                                              );
                                        },
                                  borderRadius:
                                      BorderRadius.circular(context.radii.md),
                                  child: Container(
                                    padding: context.insets.lg,
                                    decoration: BoxDecoration(
                                      color:
                                          Theme.of(context).colorScheme.surface,
                                      border: Border.all(
                                        color: isSelected
                                            ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                            : Theme.of(context)
                                                .colorScheme
                                                .tertiary,
                                        width: isSelected ? 2 : 1,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                          context.radii.md),
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          currency['flag']!,
                                          style: const TextStyle(fontSize: 32),
                                        ),
                                        Gaps.gapW16,
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                currency['name']!,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                              Gaps.gap4,
                                              Text(
                                                '${currency['code']} (${currency['symbol']})',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSecondary,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isSelected)
                                          Icon(
                                            Icons.check_circle,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            size: UiConstants.iconSizeLg,
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
