import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/responsive_page.dart';
import 'package:hodler/features/settings/domain/settings_error_mapper.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../application/settings_bloc.dart';
import '../../application/settings_event.dart';
import '../../application/settings_state.dart';

/// Lets the user configure the minimum number of years Bitcoin must be held
/// before a sale is considered tax-exempt.
///
/// A value of 0 means there is no minimum holding period, so every gain is
/// always tax-exempt. Selecting a tile saves immediately and returns to the
/// previous screen on success.
class TaxExemptionPeriodPage extends StatefulWidget {
  const TaxExemptionPeriodPage({super.key});

  @override
  State<TaxExemptionPeriodPage> createState() => _TaxExemptionPeriodPageState();
}

class _TaxExemptionPeriodPageState extends State<TaxExemptionPeriodPage> {
  static const int _alwaysTaxableHoldingPeriod = -1;
  static const int _minimumHoldingPeriod = 0;
  static const int _maximumHoldingPeriod = 10;
  static const int _defaultHoldingPeriod = 1;

  int _selectedHoldingPeriod = _defaultHoldingPeriod;
  int _persistedHoldingPeriod = _defaultHoldingPeriod;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<SettingsBloc>().state;
    if (state is SettingsLoaded) {
      _selectedHoldingPeriod = state.taxExemptionHoldingPeriod;
      _persistedHoldingPeriod = state.taxExemptionHoldingPeriod;
    }
  }

  void _selectHoldingPeriod(int holdingPeriodInYears) {
    if (_isSaving || holdingPeriodInYears == _selectedHoldingPeriod) return;

    setState(() {
      _selectedHoldingPeriod = holdingPeriodInYears;
      _isSaving = true;
    });

    context.read<SettingsBloc>().add(
          ChangeTaxExemptionPeriod(
            holdingPeriodInYears: holdingPeriodInYears,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notificationService = getIt<NotificationService>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.taxExemptionPeriod)),
      body: BlocListener<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is TaxExemptionPeriodChanged) {
            setState(() => _isSaving = false);
            Navigator.pop(context, state.holdingPeriodInYears);
          } else if (state is SettingsError) {
            setState(() {
              _isSaving = false;
              _selectedHoldingPeriod = _persistedHoldingPeriod;
            });
            notificationService.error(
              context,
              localizedSettingsError(context, state.message),
            );
          }
        },
        child: Column(
          children: [
            if (_isSaving) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: SingleChildScrollView(
                child: ResponsivePageBody(
                  maxWidth: 1200,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final infoColumn = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildInfoCard(
                            context,
                            l10n.taxExemptionPeriodDescription,
                          ),
                          const SizedBox(height: 20),
                          _buildAlwaysTaxableTile(
                            context,
                            l10n.taxExemptionAlwaysTaxable,
                          ),
                        ],
                      );
                      final periodColumn = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.taxExemptionPeriod,
                            style: context.theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          GridView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: 2.6,
                            ),
                            itemCount: _maximumHoldingPeriod -
                                _minimumHoldingPeriod +
                                1,
                            itemBuilder: (context, index) {
                              final holdingPeriod =
                                  _minimumHoldingPeriod + index;
                              return _buildHoldingPeriodTile(
                                context,
                                holdingPeriod: holdingPeriod,
                                label:
                                    l10n.taxExemptionPeriodYears(holdingPeriod),
                              );
                            },
                          ),
                        ],
                      );

                      final content = constraints.maxWidth >= 900
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 2, child: infoColumn),
                                const SizedBox(width: 24),
                                Expanded(flex: 3, child: periodColumn),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                infoColumn,
                                const SizedBox(height: 20),
                                periodColumn,
                              ],
                            );

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: content,
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, String description) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: context.glassCard,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppThemes.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.info_outline,
              color: AppThemes.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              description,
              style: context.theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurface.withValues(alpha: 0.8),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlwaysTaxableTile(BuildContext context, String label) {
    final cs = Theme.of(context).colorScheme;
    final isSelected = _selectedHoldingPeriod == _alwaysTaxableHoldingPeriod;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: _isSaving
            ? null
            : () => _selectHoldingPeriod(_alwaysTaxableHoldingPeriod),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? cs.primary.withValues(alpha: 0.12) : cs.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? cs.primary : Colors.transparent,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.money_off, color: cs.primary, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: context.theme.textTheme.titleSmall?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: cs.primary, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHoldingPeriodTile(
    BuildContext context, {
    required int holdingPeriod,
    required String label,
  }) {
    final cs = Theme.of(context).colorScheme;
    final isSelected = _selectedHoldingPeriod == holdingPeriod;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: _isSaving ? null : () => _selectHoldingPeriod(holdingPeriod),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? cs.primary.withValues(alpha: 0.12) : cs.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? cs.primary : Colors.transparent,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.theme.textTheme.titleSmall?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: cs.primary, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
