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
    this.initialEmoji = '0',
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
    _selectedIndex = int.tryParse(widget.initialEmoji) ?? 0;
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: colors.map((color) {
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = color),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: _selectedColor == color
                        ? Border.all(color: Colors.white, width: 3)
                        : null,
                  ),
                  child: _selectedColor == color
                      ? const Icon(
                          Icons.currency_bitcoin_outlined,
                          color: Colors.white,
                          size: 18,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(icons.length, (index) {
              return GestureDetector(
                onTap: () => setState(() => _selectedIndex = index),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedIndex == index
                        ? Theme.of(context)
                            .colorScheme
                            .secondary
                            .withValues(alpha: 0.2)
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
