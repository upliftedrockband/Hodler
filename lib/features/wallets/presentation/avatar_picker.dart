import 'package:flutter/material.dart';
import 'package:hodler/core/utils/wallet_icons.dart';
import 'package:hodler/features/wallets/presentation/wallet_avatar.dart';
import 'package:hodler/l10n/app_localizations.dart';

class AvatarPicker extends StatefulWidget {
  final ValueChanged<String> onEmojiSelected;
  final ValueChanged<Color> onColorSelected;
  final String initialEmoji;
  final Color initialColor;

  /// The wallet brand's mark, offered as the default avatar. Null for wallets
  /// without a brand (manual entry), which only offer icon and colour.
  final String? brandCode;

  const AvatarPicker({
    super.key,
    required this.onEmojiSelected,
    required this.onColorSelected,
    this.initialEmoji = WalletIcons.defaultCodePoint,
    this.initialColor = Colors.blue,
    this.brandCode,
  });

  @override
  State<AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends State<AvatarPicker> {
  late String _selectedEmoji;
  late Color _selectedColor;
  static const List<Color> colors = [
    Color(0xFF2E1065),
    Color(0xFF1A237E),
    Color(0xFF1B5E20),
    Color(0xFFB71C1C),
    Color(0xFF4A148C),
    Color(0xFF004D40),
    Color(0xFF3E2723),
  ];

  @override
  void initState() {
    super.initState();
    _selectedEmoji = widget.initialEmoji.isEmpty
        ? WalletIcons.defaultCodePoint
        : widget.initialEmoji;
    _selectedColor = widget.initialColor;
  }

  bool get _usesBrand => widget.brandCode == _selectedEmoji;

  void _selectBrand() {
    final brandCode = widget.brandCode;
    if (brandCode == null) return;
    setState(() => _selectedEmoji = brandCode);
  }

  void _selectColor(Color color) {
    setState(() {
      _selectedColor = color;
      // Choosing a colour means leaving the brand mark behind; start from the
      // default glyph rather than keeping a brand code that ignores colour.
      if (_usesBrand) _selectedEmoji = WalletIcons.defaultCodePoint;
    });
  }

  void _selectIcon(int index) {
    setState(() => _selectedEmoji = WalletIcons.toCodePoint(index));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final icons = WalletIcons.allIcons;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WalletAvatar(icon: _selectedEmoji, color: _selectedColor, size: 80),
          if (widget.brandCode != null) ...[
            const SizedBox(height: 16),
            Semantics(
              button: true,
              selected: _usesBrand,
              label: l10n.useWalletLogo,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _selectBrand,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _usesBrand
                                  ? theme.colorScheme.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: WalletAvatar(
                            icon: widget.brandCode!,
                            color: _selectedColor,
                            size: 38,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.useWalletLogo,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _usesBrand
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ] else
            const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              for (var i = 0; i < colors.length; i++)
                Semantics(
                  button: true,
                  selected: _selectedColor == colors[i] && !_usesBrand,
                  label: '${l10n.avatarColorOption} ${i + 1}',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _selectColor(colors[i]),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: colors[i],
                            shape: BoxShape.circle,
                            border: _selectedColor == colors[i] && !_usesBrand
                                ? Border.all(color: Colors.white, width: 3)
                                : null,
                          ),
                          child: _selectedColor == colors[i] && !_usesBrand
                              ? const Icon(
                                  Icons.currency_bitcoin_outlined,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(icons.length, (index) {
              final selected =
                  !_usesBrand &&
                  _selectedEmoji == WalletIcons.toCodePoint(index);
              return Semantics(
                button: true,
                selected: selected,
                label: '${l10n.avatarIconOption} ${index + 1}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _selectIcon(index),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: selected
                              ? theme.colorScheme.secondary.withValues(
                                  alpha: 0.2,
                                )
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          icons[index],
                          size: 28,
                          color: selected ? theme.colorScheme.secondary : null,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onEmojiSelected(_selectedEmoji);
                widget.onColorSelected(_selectedColor);
                Navigator.pop(context, {
                  'emoji': _selectedEmoji,
                  'color': _selectedColor,
                });
              },
              child: Text(l10n.saveAvatar),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
          ),
        ],
      ),
    );
  }
}
