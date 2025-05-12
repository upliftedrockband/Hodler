import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MoneyInputField extends StatefulWidget {
  final String hintText;
  final String validationMessage;
  final Icon suffixIcon;
  final String labelText;

  MoneyInputField({
    super.key,
    this.labelText = 'Amount',
    this.hintText = '0.00',
    this.suffixIcon = const Icon(Icons.monetization_on),
    this.validationMessage = 'Please enter a valid amount',
  });

  final TextEditingController _fieldController = TextEditingController();

  String get inputValue => _fieldController.text;

  @override
  State<MoneyInputField> createState() => _MoneyInputFieldState();
}

class _MoneyInputFieldState extends State<MoneyInputField> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(10.0),
      child: TextFormField(
        controller: widget._fieldController,
        decoration: InputDecoration(
          border: OutlineInputBorder(),
          labelText: widget.labelText,
          hintText: widget.hintText,
          hintStyle: TextStyle(color: Colors.grey),
          suffixIcon: widget.suffixIcon,
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
        ],
        validator: (value) {
          if (value == null || value.isEmpty) return widget.validationMessage;
          if (double.tryParse(value) == null) return 'Invalid number';
          return null;
        },
      ),
    );
  }
}
