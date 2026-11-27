import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/utils/wallet_icons.dart';
import 'package:hodler/core/widgets/hodler_action_button.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:hodler/features/wallets/domain/wallet_type.dart';
import 'package:hodler/features/wallets/presentation/bitcoin_address_input_field.dart';
import 'package:hodler/l10n/app_localizations.dart';

import 'avatar_picker.dart';

enum _ConnectStep { selection, configuration }

class ConnectWalletForm extends StatefulWidget {
  const ConnectWalletForm({super.key, this.walletTypes});

  /// Wallet types to offer; defaults to the ones Hodler supports.
  ///
  /// When only one type is available the selection step is skipped and the
  /// form opens directly on its configuration step.
  final List<WalletType>? walletTypes;

  @override
  State<ConnectWalletForm> createState() => _ConnectWalletFormState();
}

class _ConnectWalletFormState extends State<ConnectWalletForm> {
  final _addressController = TextEditingController();
  final _nameController = TextEditingController();
  Color _avatarColor = const Color(0xFF2E1065);
  String _avatarEmoji = '0';
  bool _treatTransactionsAsInvestments = false;
  _ConnectStep _step = _ConnectStep.selection;
  WalletType _selectedType = WalletType.manual;
  late final List<WalletType> _types;
  bool _defaultsApplied = false;

  bool get _isBitBox => _selectedType == WalletType.bitbox;

  bool get _hasSelectionStep => _types.length > 1;

  bool get _isValid =>
      _addressController.text.trim().isNotEmpty &&
      _nameController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    final types = widget.walletTypes ?? WalletType.selectable;
    _types = types.isEmpty ? const [WalletType.manual] : types;
    if (!_hasSelectionStep) {
      // Nothing to choose: open straight on the single wallet's form.
      _selectedType = _types.single;
      _step = _ConnectStep.configuration;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_defaultsApplied) return;
    _defaultsApplied = true;
    if (!_hasSelectionStep && _selectedType == WalletType.bitbox) {
      _setWalletName(AppLocalizations.of(context)!.bitboxDefaultWalletName);
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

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
                        Expanded(
                          child: Text(
                            l10n.connectWallet,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.close,
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_hasSelectionStep) ...[
                      Row(
                        children: [
                          _buildStepIndicator(0, l10n.choose),
                          Expanded(child: _buildStepLine(0)),
                          _buildStepIndicator(1, l10n.configure),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ] else
                      const SizedBox(height: 8),
                    if (_step == _ConnectStep.selection)
                      _buildSelection(l10n, theme)
                    else
                      _buildConfiguration(l10n, theme),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label) {
    final isActive = _step.index >= step;
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '${step + 1}',
              style: TextStyle(
                color: isActive
                    ? Colors.white
                    : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int step) {
    final isActive = _step.index > step;
    return Container(
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: isActive
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15),
    );
  }

  Widget _buildSelection(AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.selectWalletHint,
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
          ),
          itemCount: _types.length,
          itemBuilder: (context, index) {
            final type = _types[index];
            return _WalletTypeTile(
              type: type,
              label: _walletTypeLabel(type, l10n),
              onTap: () => _selectWallet(type),
            );
          },
        ),
      ],
    );
  }

  Widget _buildConfiguration(AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Semantics(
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
        ),
        const SizedBox(height: 8),
        Text(
          l10n.tapToChooseAvatar,
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        if (_isBitBox) ...[
          const _BitBoxInfoCard(),
          const SizedBox(height: 16),
          BitcoinAddressInputField(
            controller: _addressController,
            labelText: l10n.bitboxDescriptorLabel,
            hintText: l10n.bitboxDescriptorHint,
            helperText: l10n.bitboxDescriptorHelper,
            onChanged: (_) => setState(() {}),
          ),
        ] else ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.enterAddressManually,
              style: theme.textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: 8),
          BitcoinAddressInputField(
            controller: _addressController,
            onChanged: (_) => _updateWalletName(),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.walletManualHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            labelText: l10n.walletName,
            hintText: l10n.enterWalletName,
            suffixText: '${_nameController.text.length}/24',
          ),
          maxLength: 24,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        _TreatTransactionsAsInvestmentsTile(
          value: _treatTransactionsAsInvestments,
          onChanged: (value) =>
              setState(() => _treatTransactionsAsInvestments = value),
        ),
        const SizedBox(height: 16),
        HodlerActionButton(
          onPressed: _isValid ? _onConnectWallet : null,
          text: l10n.connectWallet,
          isPrimary: true,
        ),
        if (_hasSelectionStep)
          HodlerActionButton(
            onPressed: _resetToSelection,
            text: l10n.changeWallet,
            icon: Icons.arrow_back,
          ),
        HodlerActionButton(
          onPressed: () => Navigator.pop(context),
          text: l10n.cancel,
        ),
      ],
    );
  }

  void _selectWallet(WalletType type) {
    setState(() {
      _selectedType = type;
      _step = _ConnectStep.configuration;
      _addressController.clear();
      if (type == WalletType.bitbox) {
        _setWalletName(AppLocalizations.of(context)!.bitboxDefaultWalletName);
      } else {
        _nameController.clear();
      }
    });
  }

  void _resetToSelection() {
    setState(() {
      _step = _ConnectStep.selection;
      _selectedType = WalletType.manual;
      _addressController.clear();
      _nameController.clear();
    });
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
    if (address.isEmpty) {
      _nameController.clear();
    } else if (address.length > 10) {
      _setWalletName(FormattingService.shorten(address));
    }
    setState(() {});
  }

  void _setWalletName(String name) {
    final label = name.length > 24 ? name.substring(0, 24) : name;
    _nameController.text = label;
    _nameController.selection = TextSelection.collapsed(offset: label.length);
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
    context.read<PortfolioBloc>().add(
      ConnectWallet(
        [address],
        name,
        _avatarEmoji,
        avatarColor,
        treatTransactionsAsInvestments: _treatTransactionsAsInvestments,
      ),
    );
    Navigator.pop(context);
  }

  String _walletTypeLabel(WalletType type, AppLocalizations l10n) {
    switch (type) {
      case WalletType.bitbox:
        return l10n.walletTypeBitbox;
      case WalletType.ledger:
        return l10n.walletTypeLedger;
      case WalletType.trezor:
        return l10n.walletTypeTrezor;
      case WalletType.cake:
        return l10n.walletTypeCake;
      case WalletType.trust:
        return l10n.walletTypeTrust;
      case WalletType.manual:
        return l10n.walletTypeManual;
    }
  }
}

class _BitBoxInfoCard extends StatelessWidget {
  const _BitBoxInfoCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.spacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(context.radii.md),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.bitboxDescriptorInfoTitle,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.bitboxDescriptorInfo,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletTypeTile extends StatelessWidget {
  const _WalletTypeTile({
    required this.type,
    required this.label,
    required this.onTap,
  });

  final WalletType type;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.04)
                : Colors.black.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.08),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLogo(theme),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(ThemeData theme) {
    if (type == WalletType.bitbox) {
      return Image.asset(
        'assets/images/wallets/bitbox.png',
        width: 32,
        height: 32,
        fit: BoxFit.contain,
        color: theme.colorScheme.onSurface,
        colorBlendMode: BlendMode.srcIn,
      );
    }
    return Icon(_iconFor(type), size: 36, color: theme.colorScheme.primary);
  }

  IconData _iconFor(WalletType type) {
    switch (type) {
      case WalletType.bitbox:
        return Icons.account_balance_wallet_outlined;
      case WalletType.ledger:
        return Icons.credit_card;
      case WalletType.trezor:
        return Icons.shield_outlined;
      case WalletType.cake:
        return Icons.cake_outlined;
      case WalletType.trust:
        return Icons.verified_user_outlined;
      case WalletType.manual:
        return Icons.keyboard_outlined;
    }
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
