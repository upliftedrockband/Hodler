import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:identity_demo/features/dashboard/presentation/wallets/bitcoin_address_input_field.dart';

import 'avatar_picker.dart';

class ConnectWalletForm extends StatefulWidget {
  final Function(String, String, String, Color) onSubmit;

  const ConnectWalletForm({
    super.key,
    required this.onSubmit,
  });

  @override
  State<ConnectWalletForm> createState() => _ConnectWalletFormState();
}

class _ConnectWalletFormState extends State<ConnectWalletForm> {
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
    return Scaffold(
      appBar: AppBar(
        title: Text('Connect Bitcoin Wallet'),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar picker
            // Todo: Replace with actual avatar picker
            GestureDetector(
              onTap: _showAvatarPicker,
              child: CircleAvatar(
                radius: 40,
                backgroundColor: _avatarColor,
                child: Text(
                  _avatarEmoji,
                  style: const TextStyle(fontSize: 30),
                ),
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
            ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
              child: Text('Connect Wallet'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              child: Text('Cancel'),
            ),
          ],
        ),
      ),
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
        const SnackBar(
          content: Text('Please enter both address and name'),
        ),
      );
      return;
    }

    final avatarColor =
        '#${_avatarColor.toARGB32().toRadixString(16).substring(2)}';

    context
        .read<PortfolioBloc>()
        .add(ConnectWallet(address, name, _avatarEmoji, avatarColor));

    Navigator.pop(context);
  }
}
