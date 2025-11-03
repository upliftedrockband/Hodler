import 'package:flutter/material.dart';

class FilterChoiceChip extends StatefulWidget {
  final List<String> values;
  final String? selectedValue;
  final Function(String?)? onSelectionChanged;

  const FilterChoiceChip({
    super.key,
    required this.values,
    this.selectedValue,
    this.onSelectionChanged,
  });

  @override
  State<FilterChoiceChip> createState() => _FilterChoiceChipState();
}

class _FilterChoiceChipState extends State<FilterChoiceChip> {
  String? _internalSelectedValue;

  List<String> get values => widget.values;

  String? get selectedValue =>
      widget.selectedValue ?? _internalSelectedValue;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: values.map((value) {
        return ChoiceChip(
          showCheckmark: false,
          label: Text(value),
          selected: selectedValue == value,
          onSelected: (selected) {
            final newValue = selected ? value : null;
            setState(() {
              _internalSelectedValue = newValue;
            });
            widget.onSelectionChanged?.call(newValue);
          },
          selectedColor: Theme.of(context).colorScheme.secondary,
          labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontFamily: 'Inter',
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: 12,
                letterSpacing: 0.0,
              ),
          backgroundColor: const Color(0x1A4CAF50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }).toList(),
    );
  }
}
