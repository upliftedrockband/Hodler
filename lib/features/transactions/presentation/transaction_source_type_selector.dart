import 'package:flutter/material.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../../core/models/transaction_source_dto.dart';

class TransactionSourceTypeSelector extends StatelessWidget {
  final TransactionSourceType? selectedType;
  final ValueChanged<TransactionSourceType> onTypeSelected;

  const TransactionSourceTypeSelector({
    super.key,
    this.selectedType,
    required this.onTypeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var optionTextStyle = theme.textTheme.bodyLarge?.copyWith(
      fontFamily: 'Inter',
      color: theme.colorScheme.onPrimary,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.0,
    );

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<TransactionSourceType>(
          showSelectedIcon: false,
          emptySelectionAllowed: true,
          style: SegmentedButton.styleFrom(
            backgroundColor: theme.colorScheme.surface,
            selectedBackgroundColor: theme.colorScheme.secondary,
          ),
          segments: TransactionSourceType.values
              .map(
                (type) => ButtonSegment(
                  value: type,
                  label: Text(type.getLocalizedDisplayName(context),
                      style: optionTextStyle),
                ),
              )
              .toList(),
          selected: selectedType != null ? {selectedType!} : {},
          onSelectionChanged: (Set<TransactionSourceType> selection) {
            onTypeSelected(selection.first);
          },
        ),
      ),
    );
  }
}

extension on TransactionSourceType {
  String getLocalizedDisplayName(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (this) {
      case TransactionSourceType.wallet:
        return l10n.wallet;
      case TransactionSourceType.cryptoExchange:
        return l10n.exchange;
    }
  }
}
