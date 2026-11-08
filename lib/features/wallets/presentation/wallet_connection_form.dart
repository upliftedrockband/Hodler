import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/utils/wallet_icons.dart';
import 'package:hodler/core/widgets/hodler_action_button.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:hodler/features/wallets/data/wallet_connect_service.dart';
import 'package:hodler/features/wallets/domain/wallet_connect_result.dart';
import 'package:hodler/features/wallets/presentation/bitcoin_address_input_field.dart';
import 'package:hodler/features/wallets/presentation/wallet_connect_sheet.dart';
import 'package:hodler/l10n/app_localizations.dart';

import 'avatar_picker.dart';

class ConnectWalletForm extends StatefulWidget {
  const ConnectWalletForm({super.key, this.walletConnectService});

  /// Injected in tests; production resolves the registered service.
  final WalletConnectClient? walletConnectService;

  @override
  State<ConnectWalletForm> createState() => _ConnectWalletFormState();
}

class _ConnectWalletFormState extends State<ConnectWalletForm> {
  final _addressController = TextEditingController();
  final _nameController = TextEditingController();
  Color _avatarColor = const Color(0xFF2E1065);
  String _avatarEmoji = '0';
  bool _treatTransactionsAsInvestments = false;
  List<String> _walletAddresses = const [];

  WalletConnectClient? get _walletConnect {
    final injected = widget.walletConnectService;
    if (injected != null) return injected;
    if (getIt.isRegistered<WalletConnectClient>()) {
      return getIt<WalletConnectClient>();
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadWalletConnectConfiguration();
  }

  Future<void> _loadWalletConnectConfiguration() async {
    final service = _walletConnect;
    if (service == null) return;

    await service.ensureConfiguration();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _addressController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _addressController.text.trim().isNotEmpty &&
      _nameController.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Container(
          decoration: context.glassBottomSheet,
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.connectWallet,
                          style: theme.textTheme.titleLarge,
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: AppLocalizations.of(context)!.close,
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_walletConnect?.isConfigured ?? false) ...[
                      HodlerActionButton(
                        onPressed: _connectWithWalletConnect,
                        text: l10n.connectWithWalletConnect,
                        icon: Icons.qr_code_2,
                        isPrimary: true,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.walletConnectDescription,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      _ManualEntryDivider(text: l10n.orEnterAddressManually),
                      const SizedBox(height: 8),
                    ],
                    Semantics(
                      button: true,
                      label: l10n.tapToChooseAvatar,
                      child: GestureDetector(
                        onTap: _showAvatarPicker,
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: _avatarColor,
                          child: Icon(
                            WalletIcons.fromCodePoint(_avatarEmoji),
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.tapToChooseAvatar,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 16),
                    BitcoinAddressInputField(
                      controller: _addressController,
                      onChanged: (value) {
                        if (_walletAddresses.isNotEmpty) {
                          setState(() => _walletAddresses = const []);
                        }
                        _updateWalletName();
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: l10n.walletName,
                        hintText: l10n.enterWalletName,
                        suffixText: '${_nameController.text.length}/24',
                      ),
                      maxLength: 24,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    _TreatTransactionsAsInvestmentsTile(
                      value: _treatTransactionsAsInvestments,
                      onChanged: (value) => setState(
                        () => _treatTransactionsAsInvestments = value,
                      ),
                    ),
                    const SizedBox(height: 16),
                    HodlerActionButton(
                      onPressed: _isValid ? _onConnectWallet : null,
                      text: l10n.connectWallet,
                      isPrimary: true,
                    ),
                    HodlerActionButton(
                      onPressed: () => Navigator.pop(context),
                      text: l10n.cancel,
                    ),
                  ],
                ),
              ),
            ),
          ),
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
      setState(() {});
    }
  }

  Future<void> _connectWithWalletConnect() async {
    final service = _walletConnect;
    if (service == null) return;
    final result = await showModalBottomSheet<WalletConnectResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: WalletConnectSheet(service: service),
      ),
    );
    if (!mounted || result == null) return;
    _applyWalletConnectResult(result);
  }

  void _applyWalletConnectResult(WalletConnectResult result) {
    if (result.addresses.isEmpty) return;

    final primary = result.addresses.first;
    final rawName = result.walletName.trim();
    final name = rawName.isNotEmpty
        ? rawName
        : FormattingService.shorten(primary);
    final label = name.length > 24 ? name.substring(0, 24) : name;
    setState(() {
      _addressController.text = primary;
      _nameController.text = label;
      _nameController.selection = TextSelection.collapsed(offset: label.length);
      _walletAddresses = result.addresses;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.walletConnectConnected),
      ),
    );
  }

  void _onConnectWallet() {
    final l10n = AppLocalizations.of(context)!;
    final address = _addressController.text.trim();
    final name = _nameController.text.trim();
    if (address.isEmpty || name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.enterAddressAndName)));
      return;
    }
    final avatarColor = FormattingService.colorToHex(_avatarColor);
    final addresses = _walletAddresses.isNotEmpty
        ? _walletAddresses
        : [address];
    context.read<PortfolioBloc>().add(
      ConnectWallet(
        addresses,
        name,
        _avatarEmoji,
        avatarColor,
        treatTransactionsAsInvestments: _treatTransactionsAsInvestments,
      ),
    );
    Navigator.pop(context);
  }
}

class _ManualEntryDivider extends StatelessWidget {
  const _ManualEntryDivider({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Row(
      children: [
        const Expanded(child: Divider()),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(text, style: style, textAlign: TextAlign.center),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

class _TreatTransactionsAsInvestmentsTile extends StatelessWidget {
  const _TreatTransactionsAsInvestmentsTile({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Material(
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(context.radii.md),
      clipBehavior: Clip.antiAlias,
      child: CheckboxListTile(
        value: value,
        onChanged: (checked) => onChanged(checked ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.symmetric(horizontal: context.spacing.sm),
        activeColor: theme.colorScheme.primary,
        checkColor: theme.colorScheme.onPrimary,
        title: Text(
          l10n.treatTransactionsAsInvestments,
          style: theme.textTheme.titleSmall,
        ),
        subtitle: Text(
          l10n.treatTransactionsAsInvestmentsInfo,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
