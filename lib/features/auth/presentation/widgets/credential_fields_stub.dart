import 'package:flutter/material.dart';

/// Email + password fields for the login / registration form.
///
/// This is the non-web implementation: regular Flutter [TextFormField]s inside
/// an [AutofillGroup], which lets Android, iOS and desktop autofill services
/// (including password managers integrated with them) recognize and fill the
/// fields.
///
/// Web uses a different implementation (see `credential_fields_web.dart`)
/// because Flutter web only gives the focused field a real DOM input.
class CredentialFields extends StatelessWidget {
  const CredentialFields({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.emailLabel,
    required this.passwordLabel,
    required this.emailHint,
    required this.passwordHint,
    required this.emailValidator,
    required this.passwordValidator,
    this.onSubmitted,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String emailLabel;
  final String passwordLabel;
  final String emailHint;
  final String passwordHint;
  final String? Function(String? value) emailValidator;
  final String? Function(String? value) passwordValidator;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      key: const ValueKey('loginForm'),
      onDisposeAction: AutofillContextAction.commit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: emailController,
            autofocus: true,
            autocorrect: false,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [
              AutofillHints.username,
              AutofillHints.email,
            ],
            decoration: InputDecoration(
              labelText: emailLabel,
              hintText: emailHint,
              prefixIcon: const Icon(Icons.alternate_email),
            ),
            validator: emailValidator,
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: passwordController,
            obscureText: true,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: passwordLabel,
              hintText: passwordHint,
              prefixIcon: const Icon(Icons.lock),
            ),
            validator: passwordValidator,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onFieldSubmitted:
                onSubmitted == null ? null : (_) => onSubmitted!(),
          ),
        ],
      ),
    );
  }
}
