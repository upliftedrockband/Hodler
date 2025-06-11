import 'package:flutter/material.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/features/dashboard/presentation/wallets/bitcoin_address_input_field.dart';

import 'avatar_picker.dart';

class WalletConnectionForm extends StatefulWidget {
  final Function(String, String, String, Color) onSubmit;

  const WalletConnectionForm({
    super.key,
    required this.onSubmit,
  });

  @override
  State<WalletConnectionForm> createState() => _WalletConnectionFormState();
}

class _WalletConnectionFormState extends State<WalletConnectionForm> {
  final _addressController = TextEditingController();
  final _nameController = TextEditingController();
  Color _avatarColor = Colors.blue;
  String _avatarEmoji = '👛';

  @override
  void dispose() {
    _addressController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Connect Bitcoin Wallet'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar picker
            GestureDetector(
              onTap: _showAvatarPicker,
              child: CircleAvatar(
                radius: 40,
                backgroundColor: _avatarColor,
                child: Text(_avatarEmoji, style: const TextStyle(fontSize: 30)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Wallet Avatar',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),

            // Address input
            BitcoinAddressInputField(
              controller: _addressController,
              onChanged: (value) => _updateWalletName(),
            ),
            const SizedBox(height: 16),

            // Name input
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Wallet Name',
                hintText: 'Enter your wallet name',
                suffixText: '${_nameController.text.length}/24',
              ),
              maxLength: 24,
              onChanged: (_) => setState(() {}), // Update char count
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submitForm,
          child: Text('Connect Wallet'),
        ),
      ],
    );
  }

  void _showAvatarPicker() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AvatarPicker(
        initialEmoji: _avatarEmoji,
        initialColor: _avatarColor,
        onEmojiSelected: (emoji) => _avatarEmoji = emoji,
        onColorSelected: (color) => _avatarColor = color,
      ),
    );

    if (result != null) {
      setState(() {
        _avatarEmoji = result['emoji'] ?? _avatarEmoji;
        _avatarColor = result['color'] ?? _avatarColor;
      });
    }
  }

  void _updateWalletName() {
    final address = _addressController.text.trim();
    if (address.length > 10) {
      final shortened = FormattingService.shorten(address);
      _nameController.text = shortened;
      _nameController.selection = TextSelection.fromPosition(
        TextPosition(offset: shortened.length),
      );
      setState(() {}); // Update char count
    }
  }

  void _submitForm() {
    final address = _addressController.text.trim();
    final name = _nameController.text.trim();

    if (address.isEmpty || name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both address and name')),
      );
      return;
    }

    // retrieve color as hex string
    widget.onSubmit(address, name, _avatarEmoji, _avatarColor);
    Navigator.pop(context);
  }
}
