import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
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
    _selectedCurrency = switch (state) {
      SettingsLoaded(:final displayCurrency) => displayCurrency.code,
      SettingsCached(:final displayCurrency) => displayCurrency.code,
      _ => _selectedCurrency,
    };
  }

  /// Column count chosen so the twelve supported currencies fill complete rows:
  /// two, three and four all divide twelve evenly, so no row is left ragged.
  static int _columnsForWidth(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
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
                          final spacing = context.spacing.md;
                          // Grow the row height with the system text size so the
                          // tile label and code never clip.
                          final textScale =
                              MediaQuery.textScalerOf(context).scale(14) / 14;
                          final scale = (textScale - 1)
                              .clamp(0.0, 1.0)
                              .toDouble();
                          final rowHeight = 120.0 + 34.0 * scale;
                          return GridView.builder(
                            padding: const EdgeInsets.only(bottom: 16),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: _columnsForWidth(
                                    constraints.maxWidth,
                                  ),
                                  crossAxisSpacing: spacing,
                                  mainAxisSpacing: spacing,
                                  mainAxisExtent: rowHeight,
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final spacing = context.spacing;
    final isSelected = _selectedCurrency == currency.code;
    final radius = BorderRadius.circular(context.radii.md);

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: Material(
          color: isSelected
              ? Color.alphaBlend(
                  colors.primary.withValues(alpha: 0.06),
                  colors.surface,
                )
              : colors.surface,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              setState(() => _selectedCurrency = currency.code);
              context.read<SettingsBloc>().add(
                ChangeDisplayCurrency(currency: currency),
              );
            },
            hoverColor: colors.onSurface.withValues(alpha: 0.04),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.sm,
                vertical: spacing.md,
              ),
              // Painted foreground so the selected ring never nudges the content.
              foregroundDecoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: isSelected ? colors.primary : colors.outline,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FlagIcon(countryCode: currency.flag, size: 34),
                      spacing.gapSm,
                      Text(
                        currency.longName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall,
                      ),
                      spacing.gapXs,
                      // The ticker leads the symbol, so keep this run LTR even
                      // in Arabic and Farsi; otherwise bidi flips it to
                      // "$ · USD".
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${currency.code} · ${currency.symbol}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (isSelected)
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: Icon(
                        Icons.check_circle,
                        color: colors.primary,
                        size: 18,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
