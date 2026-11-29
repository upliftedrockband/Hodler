import 'package:flutter/material.dart';

/// A single password field that password managers can fill.
///
/// This is the non-web implementation: a regular [TextField] with the
/// `password` autofill hint. Web uses a different implementation (see
/// `autofill_password_field_web.dart`) because Flutter web only gives the
/// focused field a real DOM input, which password-manager extensions such as
/// Bitwarden cannot fill.
class AutofillPasswordField extends StatelessWidget {
  const AutofillPasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.password],
      decoration: InputDecoration(labelText: label),
      onChanged: onChanged,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
    );
  }
}
