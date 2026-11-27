import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

class BitcoinAddressInputField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final String? labelText;
  final String? hintText;
  final String? helperText;

  const BitcoinAddressInputField({
    super.key,
    required this.controller,
    this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      autocorrect: false,
      enableSuggestions: false,
      style: AppThemes.monoBody(theme.colorScheme.onSurface),
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: labelText ?? l10n.walletAddress,
        hintText: hintText ?? l10n.enterWalletAddress,
        helperText: helperText,
        helperMaxLines: 3,
        suffixIcon: IconButton(
          tooltip: l10n.pasteAddress,
          icon: const Icon(Icons.paste),
          onPressed: () async {
            final clipboardData = await Clipboard.getData('text/plain');
            if (clipboardData?.text != null) {
              controller.text = clipboardData!.text!.trim();
              onChanged?.call(controller.text);
            }
          },
        ),
      ),
      onChanged: onChanged,
    );
  }
}
