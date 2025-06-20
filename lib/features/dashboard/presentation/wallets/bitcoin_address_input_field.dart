import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        border: OutlineInputBorder(),
        labelText: 'Wallet Address',
        hintText: 'Enter Bitcoin wallet address',
        suffixIcon: IconButton(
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
