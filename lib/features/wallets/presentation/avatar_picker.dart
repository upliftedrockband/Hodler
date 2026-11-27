import 'package:flutter/material.dart';
import 'package:hodler/core/utils/wallet_icons.dart';
import 'package:hodler/l10n/app_localizations.dart';

class AvatarPicker extends StatefulWidget {
  final ValueChanged<String> onEmojiSelected;
  final ValueChanged<Color> onColorSelected;
  final String initialEmoji;
  final Color initialColor;

  const AvatarPicker({
    super.key,
    required this.onEmojiSelected,
    required this.onColorSelected,
    this.initialEmoji = WalletIcons.defaultCodePoint,
    this.initialColor = Colors.blue,
  });

  @override
  State<AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends State<AvatarPicker> {
  late int _selectedIndex;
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
    _selectedIndex =
        int.tryParse(widget.initialEmoji) ??
        int.parse(WalletIcons.defaultCodePoint);
    _selectedColor = widget.initialColor;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final icons = WalletIcons.allIcons;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: _selectedColor,
            child: Icon(
              WalletIcons.fromCodePoint(_selectedIndex.toString()),
              size: 36,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              for (var i = 0; i < colors.length; i++)
                Semantics(
                  button: true,
                  selected: _selectedColor == colors[i],
                  label: '${l10n.avatarColorOption} ${i + 1}',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selectedColor = colors[i]),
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
                            border: _selectedColor == colors[i]
                                ? Border.all(color: Colors.white, width: 3)
                                : null,
                          ),
                          child: _selectedColor == colors[i]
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
              return Semantics(
                button: true,
                selected: _selectedIndex == index,
                label: '${l10n.avatarIconOption} ${index + 1}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedIndex = index),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: _selectedIndex == index
                              ? Theme.of(
                                  context,
                                ).colorScheme.secondary.withValues(alpha: 0.2)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          icons[index],
                          size: 28,
                          color: _selectedIndex == index
                              ? Theme.of(context).colorScheme.secondary
                              : null,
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
                final codePoint = WalletIcons.toCodePoint(_selectedIndex);
                widget.onEmojiSelected(codePoint);
                widget.onColorSelected(_selectedColor);
                Navigator.pop(context, {
                  'emoji': codePoint,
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
