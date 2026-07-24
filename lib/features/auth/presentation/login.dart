import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_event.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../application/auth_bloc.dart';
import '../application/auth_event.dart';
import '../application/auth_state.dart';

class LoginPage extends StatelessWidget {
  final notificationService = getIt<NotificationService>();

  LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          notificationService.error(context, state.message);
        }
        if (state is AuthUserCreated) {
          notificationService.success(context, AuthUserCreated.message);
        }
        if (state is AuthLoading) {
          notificationService.showSnackBar(
              context, AppLocalizations.of(context)!.loading);
        }
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1A1A1A),
                const Color(0xFF0D0D0D),
                Theme.of(context).scaffoldBackgroundColor,
              ],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            const SizedBox(height: 60),
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color:
                                    AppThemes.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Icon(
                                Icons.currency_bitcoin,
                                color: AppThemes.primary,
                                size: 44,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Hodler',
                              style: context.theme.textTheme.displayMedium
                                  ?.copyWith(fontSize: 32, letterSpacing: -1),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Your Bitcoin portfolio tracker',
                              style: context.theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 48),
                            const _LoginForm(),
                            const SizedBox(height: 24),
                            TextButton.icon(
                              onPressed: () => context
                                  .read<ServerBloc>()
                                  .add(const ClearServerUri()),
                              icon: const Icon(Icons.dns_outlined, size: 14),
                              label: Text(
                                AppLocalizations.of(context)!.changeServer,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isFormValid = false;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    emailController.addListener(_onFieldChanged);
    passwordController.addListener(_onFieldChanged);
  }

  @override
  void dispose() {
    emailController.removeListener(_onFieldChanged);
    passwordController.removeListener(_onFieldChanged);
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    final l10n = AppLocalizations.of(context)!;
    final valid = validateEmail(emailController.text, l10n) == null &&
        validatePassword(passwordController.text, l10n) == null;
    if (valid != _isFormValid) {
      setState(() => _isFormValid = valid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: context.glassCard,
          child: AutofillGroup(
            key: const ValueKey('loginForm'),
            onDisposeAction: AutofillContextAction.commit,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.login,
                      style: context.theme.textTheme.titleLarge,
                      textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: emailController,
                    autofocus: true,
                    autocorrect: false,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [
                      AutofillHints.username,
                      AutofillHints.email
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.email,
                      hintText: l10n.emailHint,
                      prefixIcon: const Icon(Icons.alternate_email),
                    ),
                    validator: (value) => validateEmail(value, l10n),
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
                      labelText: l10n.password,
                      hintText: l10n.passwordHint,
                      prefixIcon: const Icon(Icons.lock),
                    ),
                    validator: (value) => validatePassword(value, l10n),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed:
                        _isFormValid ? () => _submit(context, false) : null,
                    child: Text(l10n.login),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed:
                        _isFormValid ? () => _submit(context, true) : null,
                    child: Text(l10n.createNewAccount),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context, bool isRegister) {
    if (_formKey.currentState!.validate()) {
      final email = emailController.text;
      final password = passwordController.text;
      context.read<AuthBloc>().add(
            isRegister
                ? RegisterEvent(email: email, password: password)
                : LoginEvent(email: email, password: password),
          );
    }
  }

  String? validatePassword(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty || value.length < 6) {
      return l10n.passwordValidation;
    }
    return null;
  }

  String? validateEmail(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty || !value.contains('@')) {
      return l10n.emailValidation;
    }
    return null;
  }
}
