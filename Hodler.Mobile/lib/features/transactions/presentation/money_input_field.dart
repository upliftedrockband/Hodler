import 'package:flutter/material.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Parses a money or bitcoin amount typed with either a dot or a comma as
/// the decimal separator. Returns null for empty or non-numeric input.
double? parseDecimalAmount(String? input) {
  if (input == null) return null;
  final normalized = input.trim().replaceAll(',', '.');
  if (normalized.isEmpty) return null;
  final value = double.tryParse(normalized);
  if (value == null || !value.isFinite) return null;
  return value;
}

class MoneyInputField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final Widget suffixIcon;
  final String? validationMessage;
  final Null Function(dynamic value)? onChanged;
  const MoneyInputField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.suffixIcon,
    required this.validationMessage,
    this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: TextFormField(
        onChanged: onChanged,
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: labelText,
          suffixIcon: suffixIcon,
        ),
        validator: validationMessage == null
            ? null
            : (value) {
                if (value == null || value.isEmpty) {
                  return validationMessage;
                }
                if (parseDecimalAmount(value) == null) {
                  return l10n.pleaseEnterValidNumber;
                }
                return null;
              },
      ),
    );
  }
}
