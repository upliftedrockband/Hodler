import 'package:flutter/material.dart';

class FormFieldInputDecoration {
  static InputDecoration buildInputDecoration({
    required String labelText,
    required String hintText,
    required Icon prefixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixIcon: prefixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
