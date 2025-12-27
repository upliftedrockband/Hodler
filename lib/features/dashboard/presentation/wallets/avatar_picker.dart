import 'package:flutter/material.dart';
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
    this.initialEmoji = '👛',
    this.initialColor = Colors.blue,
  });

  @override
  State<AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends State<AvatarPicker> {
  late String _selectedEmoji;
  late Color _selectedColor;

  static const List<String> emojis = [
    '🐻',
    '🦊',
    '🐯',
    '🐮',
    '🐰',
    '🐶',
    '🦄',
    '👑',
    '🍕',
    '🍔',
    '🍟',
    '🍩',
    '🍦',
    '🍉',
    '🍎',
    '🍋',
    '💎',
    '🚀',
    '❤️',
    '🔥',
    '⚡',
    '🏦',
    '💰',
    '👛',
    '🔑',
    '🔒',
    '🔔',
    '💳',
    '🏅',
    '🌈',
    '🤖',
    '🌙',
  ];

  static const List<Color> colors = [
    Color(0xFF4F8CFF), // blue
    Color(0xFF3DD598), // green
    Color(0xFFFFC542), // yellow
    Color(0xFFFF6B6B), // red
    Color(0xFF7D5FFF), // purple
    Color(0xFF00B8D9), // teal
    Color(0xFFBDBDBD), // gray
  ];

  @override
  void initState() {
    super.initState();
    _selectedEmoji = widget.initialEmoji;
    _selectedColor = widget.initialColor;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Preview
          CircleAvatar(
            radius: 40,
            backgroundColor: _selectedColor,
            child: Text(_selectedEmoji, style: const TextStyle(fontSize: 36)),
          ),
          const SizedBox(height: 24),
          // Color row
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
                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                      : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          // Emoji grid
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: emojis.map((emoji) {
              return GestureDetector(
                onTap: () => setState(() => _selectedEmoji = emoji),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedEmoji == emoji
                        ? Theme.of(context)
                            .colorScheme
                            .secondary
                            .withOpacity(0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    emoji,
                    style: TextStyle(
                      fontSize: 28,
                      color: _selectedEmoji == emoji
                          ? Theme.of(context).colorScheme.secondary
                          : null,
                    ),
                  ),
                ),
              );
            }).toList(),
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
