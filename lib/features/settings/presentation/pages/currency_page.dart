import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/widgets/flag_icon.dart';
import 'package:hodler/core/widgets/responsive_page.dart';
import 'package:hodler/core/services/notification_service.dart';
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

  @override
  void initState() {
    super.initState();
    final state = context.read<SettingsBloc>().state;
    if (state is SettingsLoaded) {
      _selectedCurrency = state.displayCurrency.code;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FiatCurrency> get _filteredCurrencies {
    final all = FiatCurrency.values
        .where((c) => c != FiatCurrency.none)
        .toList();
    if (_searchQuery.isEmpty) return all;
    final q = _searchQuery.toLowerCase();
    return all
        .where(
          (c) =>
              c.longName.toLowerCase().contains(q) ||
              c.code.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notificationService = getIt<NotificationService>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.displayCurrency)),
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
        child: ResponsivePageBody(
          maxWidth: 1100,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: l10n.searchCurrencies,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(
                child: _filteredCurrencies.isEmpty
                    ? Center(child: Text(l10n.noCurrenciesFound))
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final useGrid = constraints.maxWidth >= 700;
                          if (!useGrid) {
                            return ListView.separated(
                              padding: const EdgeInsets.only(bottom: 16),
                              itemCount: _filteredCurrencies.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) =>
                                  _buildCurrencyTile(
                                    context,
                                    _filteredCurrencies[index],
                                  ),
                            );
                          }
                          return GridView.builder(
                            padding: const EdgeInsets.only(bottom: 16),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 420,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 4.2,
                                ),
                            itemCount: _filteredCurrencies.length,
                            itemBuilder: (context, index) => _buildCurrencyTile(
                              context,
                              _filteredCurrencies[index],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencyTile(BuildContext context, FiatCurrency currency) {
    final isSelected = _selectedCurrency == currency.code;
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: () {
        setState(() => _selectedCurrency = currency.code);
        context.read<SettingsBloc>().add(
          ChangeDisplayCurrency(currency: currency),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primary : Colors.transparent,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            FlagIcon(countryCode: currency.flag, size: 44),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    currency.longName,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    '${currency.code} (${currency.symbol})',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: primary, size: 24),
          ],
        ),
      ),
    );
  }
}
