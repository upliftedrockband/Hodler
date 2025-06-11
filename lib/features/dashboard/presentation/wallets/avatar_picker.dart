import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();
    _selectedEmoji = widget.initialEmoji;
    _selectedColor = widget.initialColor;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Choose Wallet Avatar'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Preview
          CircleAvatar(
            radius: 40,
            backgroundColor: _selectedColor,
            child: Text(_selectedEmoji, style: TextStyle(fontSize: 30)),
          ),
          const SizedBox(height: 20),

          // Emoji Picker
          Text('Select Emoji', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 60, // Adjust as needed for your emoji grid
            child: _buildEmojiGrid(),
          ),
          const SizedBox(height: 20),
          // Color Picker
          Text('Background Color',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 60, // Adjust as needed for your color grid
            child: _buildColorGrid(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            widget.onEmojiSelected(_selectedEmoji);
            widget.onColorSelected(_selectedColor);
            Navigator.pop(context);
          },
          child: Text('Confirm'),
        ),
      ],
    );
  }

  Widget _buildEmojiGrid() {
    const emojis = ['👛', '💰', '💳', '🏦', '🔐', '🗝️', '💎', '🪙'];
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 4,
      childAspectRatio: 1,
      physics: const NeverScrollableScrollPhysics(),
      children: emojis.map((emoji) {
        return GestureDetector(
          onTap: () => setState(() => _selectedEmoji = emoji),
          child: Center(
            child: Text(
              emoji,
              style: TextStyle(
                fontSize: 30,
                color: _selectedEmoji == emoji ? Colors.blue : Colors.black,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildColorGrid() {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.red,
      Colors.indigo,
      Colors.amber,
    ];

    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 4,
      childAspectRatio: 1,
      physics: const NeverScrollableScrollPhysics(),
      children: colors.map((color) {
        return GestureDetector(
          onTap: () => setState(() => _selectedColor = color),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: CircleAvatar(
              backgroundColor: color,
              child: _selectedColor == color
                  ? const Icon(Icons.check, color: Colors.white)
                  : null,
            ),
          ),
        );
      }).toList(),
    );
  }
}
