import 'package:flutter/material.dart';

/// The two-dot progress rail shared by the connect-wallet and connect-exchange
/// sheets: a filled accent circle for every reached step, a hairline between
/// them, and the step name underneath.
///
/// The accent itself is the filled circle; the label stays on the surface
/// foreground so it clears 4.5:1 in both themes instead of turning orange on
/// white.
class ConnectWizardSteps extends StatelessWidget {
  const ConnectWizardSteps({
    super.key,
    required this.currentStep,
    required this.labels,
  }) : assert(labels.length > 1);

  /// Zero-based index of the step the sheet is showing.
  final int currentStep;

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        for (var step = 0; step < labels.length; step++) ...[
          if (step > 0)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: currentStep > step - 1
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.12),
              ),
            ),
          _Step(
            number: step + 1,
            label: labels[step],
            isReached: currentStep >= step,
          ),
        ],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.label,
    required this.isReached,
  });

  final int number;
  final String label;
  final bool isReached;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isReached
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.06),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$number',
              style: theme.textTheme.labelLarge?.copyWith(
                color: isReached
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: isReached ? theme.colorScheme.onSurface : muted,
            fontWeight: isReached ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
