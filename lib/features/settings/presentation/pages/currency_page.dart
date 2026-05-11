import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/features/settings/domain/settings_error_mapper.dart';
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
  static const List<FiatCurrency> _supportedCurrencies = [
    FiatCurrency.usDollar,
    FiatCurrency.euro,
    FiatCurrency.britishPound,
    FiatCurrency.swissFranc,
    FiatCurrency.turkishLira,
    FiatCurrency.polishZloty,
    FiatCurrency.hungarianForint,
    FiatCurrency.czechKoruna,
    FiatCurrency.swedishKrona,
    FiatCurrency.danishKrone,
  ];

  List<FiatCurrency> get _filteredCurrencies {
    if (_searchQuery.isEmpty) {
      return _supportedCurrencies;
    }
    return _supportedCurrencies.where((currency) {
      final name = currency.longName.toLowerCase();
      final code = currency.code.toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || code.contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notificationService = getIt<NotificationService>();
    return BlocProvider(
      create: (context) => getIt<SettingsBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.displayCurrency),
        ),
        body: BlocListener<SettingsBloc, SettingsState>(
          listener: (context, state) {
            if (state is DisplayCurrencyChanged) {
              if (state.wasChanged) {
                notificationService.success(context, l10n.currencyUpdated);
                Navigator.pop(context, state.currency.code);
              }
            } else if (state is SettingsError) {
              notificationService.error(
                context,
                localizedSettingsError(context, state.message),
              );
            }
          },
          child: BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              final isLoading = state is SettingsLoading;
              var theme = Theme.of(context);
              var colorScheme = theme.colorScheme;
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
                        fillColor: colorScheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(context.radii.md),
                          borderSide: BorderSide(
                            color: colorScheme.tertiary,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(context.radii.md),
                          borderSide: BorderSide(
                            color: colorScheme.tertiary,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(context.radii.md),
                          borderSide: BorderSide(
                            color: colorScheme.primary,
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
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSecondary,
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
                                    _selectedCurrency == currency.code;
                                return InkWell(
                                  onTap: isLoading
                                      ? null
                                      : () {
                                          setState(() {
                                            _selectedCurrency = currency.code;
                                          });
                                          context.read<SettingsBloc>().add(
                                                ChangeDisplayCurrency(
                                                    currency: currency),
                                              );
                                        },
                                  borderRadius:
                                      BorderRadius.circular(context.radii.md),
                                  child: Container(
                                    padding: context.insets.lg,
                                    decoration: BoxDecoration(
                                      color: colorScheme.surface,
                                      border: Border.all(
                                        color: isSelected
                                            ? colorScheme.primary
                                            : colorScheme.tertiary,
                                        width: isSelected ? 2 : 0,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                          context.radii.md),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(
                                              currency.flag,
                                              style: const TextStyle(fontSize: 22),
                                            ),
                                          ),
                                        ),
                                        Gaps.gapW16,
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                currency.longName,
                                                style: theme
                                                    .textTheme.titleMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Gaps.gap4,
                                              Text(
                                                '${currency.code} (${currency.symbol})',
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color:
                                                      colorScheme.onSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isSelected)
                                          Icon(
                                            Icons.check_circle,
                                            color: colorScheme.primary,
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
