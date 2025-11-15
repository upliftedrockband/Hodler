import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
                if (double.tryParse(value) == null) {
                  return l10n.pleaseEnterValidNumber;
                }
                return null;
              },
      ),
    );
  }
}
