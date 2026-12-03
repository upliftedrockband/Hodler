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
import 'package:hodler/features/auth/data/two_factor_service.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';
import 'package:hodler/l10n/app_localizations.dart';

class TwoFactorChallengePage extends StatefulWidget {
  const TwoFactorChallengePage({super.key});

  @override
  State<TwoFactorChallengePage> createState() => _TwoFactorChallengePageState();
}

class _TwoFactorChallengePageState extends State<TwoFactorChallengePage> {
  final _codeController = TextEditingController();
  bool _useRecoveryCode = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final challenge = state is AuthTwoFactorState ? state : null;
        final verifying = state is AuthTwoFactorVerifying;
        final methods = challenge?.methods ?? const <TwoFactorMethod>[];
        final canUseRecovery = methods.contains(TwoFactorMethod.recoveryCode);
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    l10n.twoFactorRequiredTitle,
                                    style: context.theme.textTheme.titleLarge,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.twoFactorRequiredDescription,
                                    style: context.theme.textTheme.bodyMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  if (challenge?.email != null) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      challenge!.email!,
                                      style: context.theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: AppThemes.textMutedDark,
                                          ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                  if (state is AuthTwoFactorError) ...[
                                    const SizedBox(height: 16),
                                    _ErrorBanner(
                                      message: _errorText(
                                        l10n,
                                        state.messageKey,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 24),
                                  TextField(
                                    controller: _codeController,
                                    enabled: !verifying,
                                    autofocus: true,
                                    keyboardType: _useRecoveryCode
                                        ? TextInputType.text
                                        : TextInputType.number,
                                    textCapitalization: _useRecoveryCode
                                        ? TextCapitalization.characters
                                        : TextCapitalization.none,
                                    textInputAction: TextInputAction.done,
                                    maxLength: _useRecoveryCode ? null : 6,
                                    inputFormatters: _useRecoveryCode
                                        ? null
                                        : [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                          ],
                                    autofillHints: _useRecoveryCode
                                        ? null
                                        : const [AutofillHints.oneTimeCode],
                                    decoration: InputDecoration(
                                      labelText: _useRecoveryCode
                                          ? l10n.twoFactorRecoveryCode
                                          : l10n.twoFactorEnterCode,
                                      counterText: '',
                                    ),
                                    onSubmitted: (_) => _submit(challenge),
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton(
                                    onPressed: verifying
                                        ? null
                                        : () => _submit(challenge),
                                    child: verifying
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Text(l10n.twoFactorVerify),
                                  ),
                                  if (canUseRecovery) ...[
                                    const SizedBox(height: 8),
                                    TextButton(
                                      onPressed: verifying
                                          ? null
                                          : () => setState(() {
                                              _useRecoveryCode =
                                                  !_useRecoveryCode;
                                              _codeController.clear();
                                            }),
                                      child: Text(
                                        _useRecoveryCode
                                            ? l10n.twoFactorUseTotpCode
                                            : l10n.twoFactorUseRecoveryCode,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: verifying
                                        ? null
                                        : () => context.read<AuthBloc>().add(
                                            const CancelTwoFactor(),
                                          ),
                                    child: Text(l10n.backToLogin),
                                  ),
                                ],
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

  void _submit(AuthTwoFactorState? challenge) {
    if (challenge == null) return;
    final code = _codeController.text.trim();
    if (code.isEmpty) return;
    context.read<AuthBloc>().add(
      VerifyTwoFactorCode(
        code: code,
        method: _useRecoveryCode
            ? TwoFactorMethod.recoveryCode
            : TwoFactorMethod.totp,
      ),
    );
  }

  String _errorText(AppLocalizations l10n, String key) {
    switch (key) {
      case TwoFactorErrorKeys.invalidCode:
        return l10n.twoFactorInvalidCode;
      case TwoFactorErrorKeys.challengeExpired:
        return l10n.twoFactorChallengeExpired;
      case TwoFactorErrorKeys.invalidPassword:
        return l10n.twoFactorInvalidPassword;
      case TwoFactorErrorKeys.tooManyAttempts:
        return l10n.twoFactorTooManyAttempts;
      default:
        return l10n.genericErrorMessage;
    }
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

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
