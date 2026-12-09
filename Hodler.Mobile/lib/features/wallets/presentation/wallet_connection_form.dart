import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/utils/wallet_icons.dart';
import 'package:hodler/core/widgets/bottom_sheet_header.dart';
import 'package:hodler/core/widgets/connect_wizard_steps.dart';
import 'package:hodler/core/widgets/hodler_action_button.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:hodler/features/wallets/domain/wallet_type.dart';
import 'package:hodler/features/wallets/presentation/bitcoin_address_input_field.dart';
import 'package:hodler/l10n/app_localizations.dart';

import 'avatar_picker.dart';
import 'wallet_avatar.dart';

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
  String _avatarEmoji = WalletIcons.defaultCodePoint;
  bool _treatTransactionsAsInvestments = false;
  _ConnectStep _step = _ConnectStep.selection;
  WalletType _selectedType = WalletType.manual;
  late final List<WalletType> _types;
  bool _defaultsApplied = false;

  bool get _importsDescriptor => _selectedType.importsDescriptor;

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
    _avatarEmoji = _defaultAvatarCode(_selectedType);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_defaultsApplied) return;
    _defaultsApplied = true;
    if (!_hasSelectionStep && _selectedType.importsDescriptor) {
      _setWalletName(_defaultWalletName(_selectedType));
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
                    BottomSheetHeader(
                      title: l10n.connectWallet,
                      closeTooltip: l10n.close,
                    ),
                    const SizedBox(height: 8),
                    if (_hasSelectionStep) ...[
                      ConnectWizardSteps(
                        currentStep: _step.index,
                        labels: [l10n.choose, l10n.configure],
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

  Widget _buildSelection(AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.selectWalletHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            // Two columns on a phone sheet, three once the sheet is wide
            // enough for the method line to stay on one or two short lines.
            final columns = constraints.maxWidth >= 520 ? 3 : 2;
            const gap = 10.0;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: gap,
                mainAxisSpacing: gap,
                mainAxisExtent: columns == 3 ? 140 : 146,
              ),
              itemCount: _types.length,
              itemBuilder: (context, index) => _WalletTypeTile(
                type: _types[index],
                label: _walletTypeLabel(_types[index], l10n),
                method: _walletTypeMethod(_types[index], l10n),
                onTap: () => _selectWallet(_types[index]),
              ),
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
            child: Tooltip(
              message: l10n.tapToChooseAvatar,
              child: GestureDetector(
                onTap: _showAvatarPicker,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    WalletAvatar(
                      icon: _avatarEmoji,
                      color: _avatarColor,
                      size: 80,
                    ),
                    PositionedDirectional(
                      end: -3,
                      bottom: -3,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.surface,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.edit_outlined,
                          size: 15,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ],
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
        if (_importsDescriptor) ...[
          _WalletImportCard(type: _selectedType),
          const SizedBox(height: 16),
          BitcoinAddressInputField(
            controller: _addressController,
            labelText: l10n.walletDescriptorLabel,
            hintText: l10n.walletDescriptorHint,
            helperText: l10n.walletDescriptorHelper,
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
        if (_hasSelectionStep) ...[
          const SizedBox(height: 10),
          HodlerActionButton(
            onPressed: _resetToSelection,
            text: l10n.changeWallet,
            icon: Icons.arrow_back,
          ),
        ],
        const SizedBox(height: 10),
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
      _avatarEmoji = _defaultAvatarCode(type);
      if (type.importsDescriptor) {
        _setWalletName(_defaultWalletName(type));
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
      _avatarEmoji = _defaultAvatarCode(WalletType.manual);
    });
  }

  void _showAvatarPicker() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AvatarPicker(
        initialEmoji: _avatarEmoji,
        initialColor: _avatarColor,
        brandCode: _selectedType.brandAvatarCode,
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
        brand: _selectedType.brandAvatarCode,
      ),
    );
    Navigator.pop(context);
  }

  String _defaultWalletName(WalletType type) {
    final l10n = AppLocalizations.of(context)!;
    return type == WalletType.bitbox
        ? l10n.bitboxDefaultWalletName
        : _walletTypeLabel(type, l10n);
  }

  /// A branded wallet opens with its own mark; manual entry has no brand, so
  /// it keeps the Bitcoin glyph.
  String _defaultAvatarCode(WalletType type) =>
      type.brandAvatarCode ?? WalletIcons.defaultCodePoint;

  String _walletTypeLabel(WalletType type, AppLocalizations l10n) {
    switch (type) {
      case WalletType.bitbox:
        return l10n.walletTypeBitbox;
      case WalletType.coldcard:
        return l10n.walletTypeColdcard;
      case WalletType.ledger:
        return l10n.walletTypeLedger;
      case WalletType.trezor:
        return l10n.walletTypeTrezor;
      case WalletType.keystone:
        return l10n.walletTypeKeystone;
      case WalletType.liana:
        return l10n.walletTypeLiana;
      case WalletType.cake:
        return l10n.walletTypeCake;
      case WalletType.trust:
        return l10n.walletTypeTrust;
      case WalletType.manual:
        return l10n.walletTypeManual;
    }
  }

  /// One line on how this wallet hands over its key, shown under its name.
  String _walletTypeMethod(WalletType type, AppLocalizations l10n) {
    switch (type) {
      case WalletType.bitbox:
        return l10n.walletMethodBitbox;
      case WalletType.coldcard:
        return l10n.walletMethodColdcard;
      case WalletType.ledger:
        return l10n.walletMethodCoordinator;
      case WalletType.trezor:
        return l10n.walletMethodCoordinator;
      case WalletType.keystone:
        return l10n.walletMethodKeystone;
      case WalletType.liana:
        return l10n.walletMethodLiana;
      case WalletType.cake:
        return l10n.walletMethodCoordinator;
      case WalletType.trust:
        return l10n.walletMethodCoordinator;
      case WalletType.manual:
        return l10n.walletMethodManual;
    }
  }
}

class _WalletImportCard extends StatelessWidget {
  const _WalletImportCard({required this.type});

  final WalletType type;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.walletInstructionsTitle,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _instructions(l10n),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  String _instructions(AppLocalizations l10n) {
    switch (type) {
      case WalletType.bitbox:
        return l10n.bitboxInstructions;
      case WalletType.coldcard:
        return l10n.coldcardInstructions;
      case WalletType.ledger:
        return l10n.ledgerInstructions;
      case WalletType.trezor:
        return l10n.trezorInstructions;
      case WalletType.keystone:
        return l10n.keystoneInstructions;
      case WalletType.liana:
        return l10n.lianaInstructions;
      case WalletType.cake:
      case WalletType.trust:
      case WalletType.manual:
        // Not offered as a descriptor import today; this card never shows.
        return l10n.walletManualHint;
    }
  }
}

class _WalletTypeTile extends StatelessWidget {
  const _WalletTypeTile({
    required this.type,
    required this.label,
    required this.method,
    required this.onTap,
  });

  final WalletType type;
  final String label;
  final String method;
  final VoidCallback onTap;

  /// Official brand marks. Manual entry is not a brand, so it keeps a glyph.
  static const Map<WalletType, String> _logoAssets = {
    WalletType.bitbox: 'assets/images/wallets/bitbox.png',
    WalletType.coldcard: 'assets/images/wallets/coldcard.png',
    WalletType.ledger: 'assets/images/wallets/ledger.png',
    WalletType.trezor: 'assets/images/wallets/trezor.png',
    WalletType.keystone: 'assets/images/wallets/keystone.png',
    WalletType.liana: 'assets/images/wallets/liana.png',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(context.radii.md);
    final foreground = theme.colorScheme.onSurface;

    return Semantics(
      button: true,
      label: '$label, $method',
      excludeSemantics: true,
      child: Material(
        color: foreground.withValues(alpha: isDark ? 0.04 : 0.025),
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.spacing.sm,
              vertical: context.spacing.md,
            ),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: foreground.withValues(alpha: isDark ? 0.08 : 0.1),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LogoPlate(type: type, asset: _logoAssets[type]),
                const SizedBox(height: 10),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  method,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A white plate under the mark so black and red brand artwork stays legible
/// on the dark theme; on the light sheet it disappears into the surface.
class _LogoPlate extends StatelessWidget {
  const _LogoPlate({required this.type, required this.asset});

  final WalletType type;
  final String? asset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final asset = this.asset;
    return Container(
      width: 44,
      height: 44,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
      ),
      // Over the mark, never as the plate's own border: a decoration border
      // insets its child and exposed a hairline of the white plate around the
      // marks that reach the plate edge (the exchange picker had the same
      // seam).
      foregroundDecoration: isDark
          ? null
          : BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: theme.colorScheme.outline),
            ),
      child: asset == null
          ? Icon(
              Icons.keyboard_outlined,
              size: 24,
              color: theme.colorScheme.onSurface,
            )
          : Image.asset(
              asset,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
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
