import 'dart:ui';

import 'package:flutter/foundation.dart';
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
import 'package:hodler/features/wallets/data/wallet_connector.dart';
import 'package:hodler/features/wallets/domain/wallet_connector_exception.dart';
import 'package:hodler/features/wallets/domain/wallet_type.dart';
import 'package:hodler/features/wallets/presentation/bitcoin_address_input_field.dart';
import 'package:hodler/l10n/app_localizations.dart';

import 'avatar_picker.dart';

enum _ConnectStep { selection, configuration }

class ConnectWalletForm extends StatefulWidget {
  const ConnectWalletForm({super.key, this.walletConnector, this.walletTypes});

  /// Injected in tests; production resolves the registered connector.
  final WalletConnector? walletConnector;

  /// Wallet types to offer; defaults to the ones the platform supports.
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
  List<String> _walletAddresses = const [];
  _ConnectStep _step = _ConnectStep.selection;
  WalletType _selectedType = WalletType.manual;
  WalletConnectorFailure? _failure;
  bool _connecting = false;
  String? _pairingCode;
  late final List<WalletType> _types;

  WalletConnector get _connector =>
      widget.walletConnector ?? getIt<WalletConnector>();

  bool get _isManual => _selectedType == WalletType.manual;

  bool get _hasSelectionStep => _types.length > 1;

  bool get _isValid {
    final address = _isManual
        ? _addressController.text.trim()
        : (_walletAddresses.isNotEmpty ? _walletAddresses.first : '');
    return address.isNotEmpty && _nameController.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    final types = widget.walletTypes ?? WalletType.selectableOn(isWeb: kIsWeb);
    _types = types.isEmpty ? const [WalletType.manual] : types;
    if (!_hasSelectionStep) {
      // Nothing to choose: open straight on the single wallet's form.
      _selectedType = _types.single;
      _step = _ConnectStep.configuration;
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
                    if (_connecting)
                      _buildConnecting(l10n, theme)
                    else if (_step == _ConnectStep.selection)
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
        if (_failure != null) ...[
          const SizedBox(height: 16),
          _FailureBanner(message: _failureMessage(_failure!, l10n)),
        ],
      ],
    );
  }

  Widget _buildConnecting(AppLocalizations l10n, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(l10n.connectingWallet, style: theme.textTheme.bodyMedium),
          if (_pairingCode != null) ...[
            const SizedBox(height: 24),
            Text(
              l10n.pairingCodeTitle,
              style: theme.textTheme.titleSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            SelectableText(
              _pairingCode!,
              textAlign: TextAlign.center,
              style: AppThemes.monoBody(
                theme.colorScheme.onSurface,
              ).copyWith(fontSize: 28, letterSpacing: 4),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.pairingCodeHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConfiguration(AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_failure == WalletConnectorFailure.unsupported ||
            _failure == WalletConnectorFailure.blockedByBrowser) ...[
          _FailureBanner(message: _failureMessage(_failure!, l10n)),
          const SizedBox(height: 16),
        ],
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
        if (_isManual) ...[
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
            onChanged: (_) {
              if (_walletAddresses.isNotEmpty) {
                setState(() => _walletAddresses = const []);
              }
              _updateWalletName();
            },
          ),
        ] else
          _AddressList(
            label: l10n.walletAddressesFound,
            addresses: _walletAddresses,
          ),
        if (_isManual) ...[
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

  Future<void> _selectWallet(WalletType type) async {
    if (type == WalletType.manual) {
      _startManualEntry();
      return;
    }

    setState(() {
      _selectedType = type;
      _failure = null;
      _pairingCode = null;
      _connecting = true;
    });

    try {
      final addresses = await _connector.getBitcoinAddress(
        type,
        onPairingCode: _onPairingCode,
      );
      if (!mounted) return;
      if (addresses.isEmpty) {
        throw const WalletConnectorException(WalletConnectorFailure.noAddress);
      }

      final name = _walletTypeLabel(type, AppLocalizations.of(context)!);
      final label = name.length > 24 ? name.substring(0, 24) : name;
      setState(() {
        _walletAddresses = addresses;
        _addressController.text = addresses.first;
        _nameController.text = label;
        _nameController.selection = TextSelection.collapsed(
          offset: label.length,
        );
        _step = _ConnectStep.configuration;
        _connecting = false;
        _pairingCode = null;
      });
    } on WalletConnectorException catch (error) {
      if (!mounted) return;
      debugPrint(
        'Wallet connection failed for $type: '
        '${error.failure}${error.cause == null ? '' : ' (${error.cause})'}',
      );
      if (error.failure == WalletConnectorFailure.unsupported ||
          error.failure == WalletConnectorFailure.blockedByBrowser) {
        _startManualEntry(
          failure: error.failure,
          name: _walletTypeLabel(type, AppLocalizations.of(context)!),
        );
      } else {
        setState(() {
          _failure = error.failure;
          _connecting = false;
          _pairingCode = null;
        });
      }
    } catch (error) {
      if (!mounted) return;
      debugPrint('Wallet connection failed for $type: $error');
      setState(() {
        _failure = WalletConnectorFailure.unavailable;
        _connecting = false;
        _pairingCode = null;
      });
    }
  }

  void _onPairingCode(String code) {
    final trimmed = code.trim();
    if (!mounted || trimmed.isEmpty || trimmed == _pairingCode) return;
    setState(() => _pairingCode = trimmed);
  }

  void _startManualEntry({WalletConnectorFailure? failure, String? name}) {
    setState(() {
      _selectedType = WalletType.manual;
      _walletAddresses = const [];
      _failure = failure;
      _connecting = false;
      _pairingCode = null;
      _step = _ConnectStep.configuration;
      if (name != null && name.isNotEmpty) {
        final label = name.length > 24 ? name.substring(0, 24) : name;
        _nameController.text = label;
        _nameController.selection = TextSelection.collapsed(
          offset: label.length,
        );
      }
    });
  }

  void _resetToSelection() {
    setState(() {
      _step = _ConnectStep.selection;
      _selectedType = WalletType.manual;
      _walletAddresses = const [];
      _failure = null;
      _pairingCode = null;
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
    if (address.length > 10) {
      final shortened = FormattingService.shorten(address);
      _nameController.text = shortened;
      _nameController.selection = TextSelection.fromPosition(
        TextPosition(offset: shortened.length),
      );
      setState(() {});
    }
  }

  void _onConnectWallet() {
    final l10n = AppLocalizations.of(context)!;
    final address = _isManual
        ? _addressController.text.trim()
        : (_walletAddresses.isNotEmpty ? _walletAddresses.first : '');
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

  String _failureMessage(
    WalletConnectorFailure failure,
    AppLocalizations l10n,
  ) {
    switch (failure) {
      case WalletConnectorFailure.unsupported:
        return l10n.walletConnectionNotSupported;
      case WalletConnectorFailure.noDevice:
        return l10n.walletNoDeviceFound;
      case WalletConnectorFailure.blockedByBrowser:
        return l10n.walletBitBoxBlockedByBrowser;
      case WalletConnectorFailure.permissionDenied:
        return l10n.walletPermissionDenied;
      case WalletConnectorFailure.pairingRejected:
        return l10n.walletPairingRejected;
      case WalletConnectorFailure.noAddress:
        return l10n.walletNoAddressReturned;
      case WalletConnectorFailure.unavailable:
        return l10n.walletConnectionUnavailable;
    }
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
        return Icons.usb;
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

class _AddressList extends StatelessWidget {
  const _AddressList({required this.label, required this.addresses});

  final String label;
  final List<String> addresses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.spacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(context.radii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          for (final address in addresses)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: SelectableText(
                address,
                style: AppThemes.monoBody(theme.colorScheme.onSurface),
              ),
            ),
        ],
      ),
    );
  }
}

class _FailureBanner extends StatelessWidget {
  const _FailureBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.spacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(context.radii.md),
      ),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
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
