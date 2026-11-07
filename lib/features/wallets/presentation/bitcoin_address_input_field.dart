import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hodler/l10n/app_localizations.dart';

class BitcoinAddressInputField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  const BitcoinAddressInputField({
    super.key,
    required this.controller,
    this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        border: OutlineInputBorder(),
        labelText: l10n.walletAddress,
        hintText: l10n.enterWalletAddress,
        suffixIcon: IconButton(
          tooltip: l10n.pasteAddress,
          icon: const Icon(Icons.paste),
          onPressed: () async {
            final clipboardData = await Clipboard.getData('text/plain');
            if (clipboardData?.text != null) {
              controller.text = clipboardData!.text!;
              onChanged?.call(controller.text);
            }
          },
        ),
      ),
      onChanged: onChanged,
    );
  }
}
