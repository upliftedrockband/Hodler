import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/utils/wallet_icons.dart';
import 'package:hodler/core/widgets/bottom_sheet_header.dart';
import 'package:hodler/core/widgets/hodler_action_button.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/l10n/app_localizations.dart';

import 'avatar_picker.dart';
import 'wallet_avatar.dart';

/// Renames a connected wallet and replaces its avatar. The swipe on the wallet
/// card and the wallet page's edit action both open this sheet, so the two
/// entry points stay identical.
class WalletEditSheet extends StatefulWidget {
  final BitcoinWalletDto wallet;

  const WalletEditSheet({super.key, required this.wallet});

  static Future<void> show(BuildContext context, BitcoinWalletDto wallet) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => WalletEditSheet(wallet: wallet),
    );
  }

  @override
  State<WalletEditSheet> createState() => _WalletEditSheetState();
}

class _WalletEditSheetState extends State<WalletEditSheet> {
  late final TextEditingController _nameController;
  late String _avatarIcon;
  late Color _avatarColor;

  BitcoinWalletDto get wallet => widget.wallet;

  bool get _isValid => _nameController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: wallet.walletName);
    _avatarIcon = wallet.icon.isEmpty
        ? WalletIcons.defaultCodePoint
        : wallet.icon;
    _avatarColor = FormattingService.hexToColor(wallet.color);
  }

  @override
  void dispose() {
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
            child: Padding(
              // Keep the name field and Save above the keyboard.
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BottomSheetHeader(
                        title: l10n.editWallet,
                        closeTooltip: l10n.close,
                      ),
                      const SizedBox(height: 16),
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
                                    icon: _avatarIcon,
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
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: l10n.walletName,
                          hintText: l10n.enterWalletName,
                        ),
                        maxLength: 24,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _save(),
                      ),
                      const SizedBox(height: 8),
                      HodlerActionButton(
                        onPressed: _isValid ? _save : null,
                        text: l10n.save,
                        isPrimary: true,
                      ),
                      const SizedBox(height: 10),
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
      ),
    );
  }

  void _showAvatarPicker() async {
    // The brand mark is remembered by the backend, so "Use wallet logo" stays
    // available after a custom avatar replaced it. Fall back to the current
    // icon for wallets saved before the brand was persisted.
    final brandCode =
        wallet.brand ??
        (WalletIcons.isBrand(_avatarIcon) ? _avatarIcon : null);
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => AvatarPicker(
        initialEmoji: _avatarIcon,
        initialColor: _avatarColor,
        brandCode: brandCode,
        onEmojiSelected: (emoji) => _avatarIcon = emoji,
        onColorSelected: (color) => _avatarColor = color,
      ),
    );
    if (result == null || !mounted) return;

    setState(() {
      _avatarIcon = result['emoji'] ?? _avatarIcon;
      _avatarColor = result['color'] ?? _avatarColor;
    });
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    context.read<PortfolioBloc>().add(
      UpdateWallet(
        walletId: wallet.id,
        name: name,
        icon: _avatarIcon,
        color: FormattingService.colorToHex(_avatarColor),
      ),
    );
    Navigator.pop(context);
  }
}
