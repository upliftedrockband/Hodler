import 'package:flutter/material.dart';
import 'package:identity_demo/core/constants/ui_constants.dart';

class RemovableChip extends StatelessWidget {
  final String label;
  final VoidCallback onDeleted;

  const RemovableChip({
    super.key,
    required this.label,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InputChip(
      label: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
      ),
      onDeleted: onDeleted,
      deleteIcon: const Icon(Icons.close, size: UiConstants.iconSizeSm),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}
