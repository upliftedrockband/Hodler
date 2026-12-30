import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_logo.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_event.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../application/auth_bloc.dart';
import '../application/auth_event.dart';
import '../application/auth_state.dart';
import '../data/registration_status_service.dart';
import '../domain/password_policy.dart';
import 'widgets/credential_fields.dart';

class LoginPage extends StatelessWidget {
  final notificationService = getIt<NotificationService>();

  LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUserCreated) {
          notificationService.success(
            context,
            AppLocalizations.of(context)!.authUserCreated,
          );
        }
        if (state is AuthLoading || state is AuthSubmitting) {
          notificationService.showSnackBar(
            context,
            AppLocalizations.of(context)!.loading,
          );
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
                            const SizedBox(height: 32),
                            const HodlerLogoStacked(),
                            const SizedBox(height: 16),
                            // The auth backdrop is always the dark gradient, so
                            // the tagline cannot follow the app theme here.
                            Text(
                              'Your Bitcoin portfolio tracker',
                              style: context.theme.textTheme.bodyMedium
                                  ?.copyWith(color: AppThemes.textMutedDark),
                            ),
                            const SizedBox(height: 48),
                            const LoginForm(),
                            const SizedBox(height: 24),
                            // A web app served by the Hodler API is already
                            // bound to that server, so changing it would only
                            // lead back to the same origin.
                            if (!context.read<ServerBloc>().isEmbedded)
                              TextButton.icon(
                                onPressed: () => context.read<ServerBloc>().add(
                                  const ClearServerUri(),
                                ),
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

class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    this.registrationOpenLoader = loadRegistrationOpen,
  });

  /// Reports whether the instance accepts new accounts; null means unknown.
  final Future<bool?> Function() registrationOpenLoader;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isFormValid = false;
  bool _isRegistrationValid = false;
  bool _validatingRegistration = false;

  /// Unknown counts as open: the server still refuses a sign-up it does not
  /// allow, and an older instance without the status route is always open.
  bool _registrationOpen = true;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    emailController.addListener(_onFieldChanged);
    passwordController.addListener(_onFieldChanged);
    _loadRegistrationStatus();
  }

  Future<void> _loadRegistrationStatus() async {
    final open = await widget.registrationOpenLoader();
    if (!mounted || open == null || open == _registrationOpen) return;
    setState(() => _registrationOpen = open);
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
    final emailValid = validateEmail(emailController.text, l10n) == null;
    final valid =
        emailValid && validatePassword(passwordController.text, l10n) == null;
    final registrationValid =
        emailValid && PasswordPolicy.isSatisfied(passwordController.text);
    if (valid != _isFormValid || registrationValid != _isRegistrationValid) {
      setState(() {
        _isFormValid = valid;
        _isRegistrationValid = registrationValid;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final submitting = context.watch<AuthBloc>().state is AuthSubmitting;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: context.glassCard,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.login,
                  style: context.theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                CredentialFields(
                  emailController: emailController,
                  passwordController: passwordController,
                  emailLabel: l10n.email,
                  passwordLabel: l10n.password,
                  emailHint: l10n.emailHint,
                  passwordHint: l10n.passwordHint,
                  emailValidator: (value) => validateEmail(value, l10n),
                  passwordValidator: (value) => _validatingRegistration
                      ? validateRegistrationPassword(value, l10n)
                      : validatePassword(value, l10n),
                  onSubmitted: () => _submit(context, false),
                ),
                if (_registrationOpen) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.passwordPolicyRequirements,
                    key: const Key('registrationPasswordPolicy'),
                    style: context.theme.textTheme.bodySmall?.copyWith(
                      color: AppThemes.textMutedDark,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isFormValid && !submitting
                      ? () => _submit(context, false)
                      : null,
                  child: Text(l10n.login),
                ),
                const SizedBox(height: 12),
                if (_registrationOpen)
                  OutlinedButton(
                    onPressed: _isRegistrationValid && !submitting
                        ? () => _submit(context, true)
                        : null,
                    child: Text(l10n.createNewAccount),
                  )
                else
                  Text(
                    l10n.registrationClosedHint,
                    key: const Key('registrationClosedHint'),
                    textAlign: TextAlign.center,
                    style: context.theme.textTheme.bodySmall?.copyWith(
                      color: AppThemes.textMutedDark,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context, bool isRegister) {
    if (context.read<AuthBloc>().state is AuthSubmitting) {
      return;
    }
    _validatingRegistration = isRegister;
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

  String? validateRegistrationPassword(String? value, AppLocalizations l10n) {
    if (value != null && PasswordPolicy.isSatisfied(value)) {
      return null;
    }
    return l10n.passwordPolicyRequirements;
  }

  String? validateEmail(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty || !value.contains('@')) {
      return l10n.emailValidation;
    }
    return null;
  }
}
