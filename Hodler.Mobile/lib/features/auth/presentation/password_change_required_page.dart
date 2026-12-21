import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_logo.dart';
import 'package:hodler/features/auth/application/auth_bloc.dart';
import 'package:hodler/features/auth/application/auth_event.dart';
import 'package:hodler/features/auth/application/auth_state.dart';
import 'package:hodler/features/auth/domain/auth_error_mapper.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Shown after a sign-in with a temporary password an administrator issued.
///
/// The account has no session yet: the new password is sent with the change
/// token, and the result continues exactly like a login (a two-factor
/// challenge or the dashboard). The password policy is enforced by the server;
/// this page only catches an empty, short or mistyped password before sending.
class PasswordChangeRequiredPage extends StatefulWidget {
  const PasswordChangeRequiredPage({super.key});

  @override
  State<PasswordChangeRequiredPage> createState() =>
      _PasswordChangeRequiredPageState();
}

class _PasswordChangeRequiredPageState
    extends State<PasswordChangeRequiredPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _passwordVisible = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final change = state is AuthPasswordChangeState ? state : null;
        final submitting = state is AuthPasswordChangeSubmitting;
        final l10n = AppLocalizations.of(context)!;

        return Scaffold(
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
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const HodlerLogoStacked(),
                        const SizedBox(height: 40),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: context.glassCard,
                              child: AutofillGroup(
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        l10n.passwordChangeRequiredTitle,
                                        style:
                                            context.theme.textTheme.titleLarge,
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        l10n.passwordChangeRequiredDescription,
                                        style:
                                            context.theme.textTheme.bodyMedium,
                                        textAlign: TextAlign.center,
                                      ),
                                      if (change?.email != null) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          change!.email!,
                                          style: context
                                              .theme
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: AppThemes.textMutedDark,
                                              ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                      if (state is AuthPasswordChangeError) ...[
                                        const SizedBox(height: 16),
                                        _ErrorBanner(
                                          key: const Key(
                                            'passwordChangeErrorBanner',
                                          ),
                                          message:
                                              state.serverMessage ??
                                              localizedAuthError(
                                                context,
                                                state.messageKey,
                                              ),
                                        ),
                                      ],
                                      const SizedBox(height: 24),
                                      TextFormField(
                                        key: const Key('newPasswordField'),
                                        controller: _passwordController,
                                        enabled: !submitting,
                                        autofocus: true,
                                        obscureText: !_passwordVisible,
                                        autocorrect: false,
                                        enableSuggestions: false,
                                        autofillHints: const [
                                          AutofillHints.newPassword,
                                        ],
                                        textInputAction: TextInputAction.next,
                                        decoration: InputDecoration(
                                          labelText: l10n.newPassword,
                                          helperText: l10n.passwordPolicyHint,
                                          helperMaxLines: 3,
                                          suffixIcon: IconButton(
                                            tooltip: _passwordVisible
                                                ? l10n.hidePassword
                                                : l10n.showPassword,
                                            icon: Icon(
                                              _passwordVisible
                                                  ? Icons.visibility_off
                                                  : Icons.visibility,
                                            ),
                                            onPressed: () => setState(
                                              () => _passwordVisible =
                                                  !_passwordVisible,
                                            ),
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return l10n.pleaseEnterNewPassword;
                                          }
                                          if (value.length < 8) {
                                            return l10n
                                                .passwordAtLeast8Characters;
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        key: const Key('confirmPasswordField'),
                                        controller: _confirmController,
                                        enabled: !submitting,
                                        obscureText: !_passwordVisible,
                                        autocorrect: false,
                                        enableSuggestions: false,
                                        autofillHints: const [
                                          AutofillHints.newPassword,
                                        ],
                                        textInputAction: TextInputAction.done,
                                        decoration: InputDecoration(
                                          labelText: l10n.confirmNewPassword,
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return l10n
                                                .pleaseConfirmNewPassword;
                                          }
                                          if (value !=
                                              _passwordController.text) {
                                            return l10n.passwordsDoNotMatch;
                                          }
                                          return null;
                                        },
                                        onFieldSubmitted: (_) =>
                                            _submit(change),
                                      ),
                                      const SizedBox(height: 24),
                                      FilledButton(
                                        onPressed: submitting
                                            ? null
                                            : () => _submit(change),
                                        child: submitting
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                              )
                                            : Text(
                                                l10n.passwordChangeRequiredSubmit,
                                              ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextButton(
                                        onPressed: submitting
                                            ? null
                                            : () => context.read<AuthBloc>().add(
                                                const CancelPasswordChange(),
                                              ),
                                        child: Text(l10n.backToLogin),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _submit(AuthPasswordChangeState? change) {
    if (change == null || change is AuthPasswordChangeSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    TextInput.finishAutofillContext();
    context.read<AuthBloc>().add(
      CompletePasswordChange(newPassword: _passwordController.text),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        style: context.theme.textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.error,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
