import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/responsive_page.dart';
import 'package:hodler/features/auth/data/two_factor_service.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';
import 'package:hodler/features/auth/presentation/widgets/autofill_password_field.dart';
import 'package:hodler/features/settings/application/two_factor_bloc.dart';
import 'package:hodler/features/settings/application/two_factor_event.dart';
import 'package:hodler/features/settings/application/two_factor_state.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TwoFactorAuthPage extends StatelessWidget {
  const TwoFactorAuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TwoFactorBloc>()..add(const LoadTwoFactorStatus()),
      child: const _TwoFactorAuthView(),
    );
  }
}

class _TwoFactorAuthView extends StatefulWidget {
  const _TwoFactorAuthView();

  @override
  State<_TwoFactorAuthView> createState() => _TwoFactorAuthViewState();
}

class _TwoFactorAuthViewState extends State<_TwoFactorAuthView> {
  final _setupCodeController = TextEditingController();

  @override
  void dispose() {
    _setupCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.twoFactorAuth),
        leading: IconButton(
          tooltip: l10n.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: ResponsivePageBody(
          child: BlocConsumer<TwoFactorBloc, TwoFactorState>(
            listener: (context, state) {
              if (state is TwoFactorError) {
                getIt<NotificationService>().error(
                  context,
                  _errorText(l10n, state.messageKey),
                );
              }
            },
            builder: (context, state) {
              if (state is TwoFactorStatusLoaded) {
                return state.status.totpEnabled
                    ? _buildEnabled(context, state.status)
                    : _buildDisabled(context);
              }
              if (state is TwoFactorSetupReady) {
                return _buildSetup(context, state);
              }
              if (state is TwoFactorRecoveryCodesReady) {
                return _buildRecoveryCodes(context, state);
              }
              if (state is TwoFactorError) {
                return _buildError(context, state);
              }
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 64),
                child: Center(child: CircularProgressIndicator()),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDisabled(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
      child: Column(
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 64,
            color: AppThemes.primary,
          ),
          const SizedBox(height: 20),
          Text(
            l10n.twoFactorDisabled,
            style: context.theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.twoFactorNotEnabledDescription,
            style: context.theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () =>
                context.read<TwoFactorBloc>().add(const StartTotpSetup()),
            icon: const Icon(Icons.qr_code_2),
            label: Text(l10n.twoFactorSetUp),
          ),
        ],
      ),
    );
  }

  Widget _buildSetup(BuildContext context, TwoFactorSetupReady state) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      // Autofill services only see the confirmation field when it belongs to a
      // group, so the authenticator code can be filled from an OTP suggestion.
      child: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.twoFactorSetupTitle,
              style: context.theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.twoFactorSetupDescription,
              style: context.theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: QrImageView(
                  data: state.setup.authenticatorUri,
                  size: 200,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.twoFactorScanQr,
              style: context.theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text(
              l10n.twoFactorManualKey,
              style: context.theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.glassCard.color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      state.setup.sharedKey,
                      style: const TextStyle(fontFamily: 'JetBrains Mono'),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.twoFactorCopyKey,
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () => _copy(context, state.setup.sharedKey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _setupCodeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autofillHints: const [AutofillHints.oneTimeCode],
              decoration: InputDecoration(
                labelText: l10n.twoFactorConfirmCode,
                counterText: '',
              ),
              onSubmitted: (_) => _confirmSetup(context),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => _confirmSetup(context),
              child: Text(l10n.twoFactorEnable),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                _setupCodeController.clear();
                context.read<TwoFactorBloc>()
                  ..add(const ResetTwoFactorState())
                  ..add(const LoadTwoFactorStatus());
              },
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecoveryCodes(
    BuildContext context,
    TwoFactorRecoveryCodesReady state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            state.isSetup
                ? l10n.twoFactorRecoveryCodesTitle
                : l10n.twoFactorRegenerateRecoveryCodes,
            style: context.theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.twoFactorRecoveryCodesWarning,
            style: context.theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: context.glassCard,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final code in state.codes)
                  Chip(
                    label: Text(
                      code,
                      style: const TextStyle(fontFamily: 'JetBrains Mono'),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _copy(context, state.codes.join('\n')),
            icon: const Icon(Icons.copy_all),
            label: Text(l10n.twoFactorCopyAll),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.twoFactorRecoveryCodesShownOnce,
            style: context.theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () =>
                context.read<TwoFactorBloc>().add(const LoadTwoFactorStatus()),
            child: Text(l10n.twoFactorDone),
          ),
        ],
      ),
    );
  }

  Widget _buildEnabled(BuildContext context, TwoFactorStatus status) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.verified_user, color: AppThemes.success),
            title: Text(l10n.twoFactorEnabled),
            subtitle: Text(l10n.twoFactorEnabledDescription),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.pin_outlined),
            title: Text(l10n.twoFactorRecoveryCodesRemaining),
            trailing: Text(
              '${status.recoveryCodesRemaining}',
              style: context.theme.textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _showRegenerateDialog(context),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.twoFactorRegenerateRecoveryCodes),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _showDisableDialog(context),
            icon: Icon(
              Icons.gpp_bad_outlined,
              color: Theme.of(context).colorScheme.error,
            ),
            label: Text(
              l10n.twoFactorDisableTitle,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, TwoFactorError state) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          Text(_errorText(l10n, state.messageKey), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () =>
                context.read<TwoFactorBloc>().add(const LoadTwoFactorStatus()),
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }

  void _confirmSetup(BuildContext context) {
    final code = _setupCodeController.text.trim();
    if (code.isEmpty) return;
    context.read<TwoFactorBloc>().add(ConfirmTotpSetup(code));
  }

  Future<void> _showRegenerateDialog(BuildContext context) async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _RegenerateRecoveryCodesDialog(),
    );
    if (code == null || code.isEmpty || !context.mounted) return;
    context.read<TwoFactorBloc>().add(RegenerateRecoveryCodes(code));
  }

  Future<void> _showDisableDialog(BuildContext context) async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _DisableTwoFactorDialog(),
    );
    if (result == null || !context.mounted) return;
    context.read<TwoFactorBloc>().add(
      DisableTwoFactor(password: result.$1, code: result.$2),
    );
  }

  void _copy(BuildContext context, String value) {
    Clipboard.setData(ClipboardData(text: value));
    getIt<NotificationService>().success(
      context,
      AppLocalizations.of(context)!.copiedToClipboard,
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
      case TwoFactorErrorKeys.setupFailed:
        return l10n.twoFactorSetupFailed;
      case TwoFactorErrorKeys.enableFailed:
        return l10n.twoFactorEnableFailed;
      case TwoFactorErrorKeys.disableFailed:
        return l10n.twoFactorDisableFailed;
      case TwoFactorErrorKeys.recoveryCodesFailed:
        return l10n.twoFactorRecoveryCodesFailed;
      default:
        return l10n.genericErrorMessage;
    }
  }
}

/// Code entry shared by the 2FA confirmation dialogs.
///
/// The backend verifies a current authenticator code or one of the account's
/// recovery codes, so the field starts on the 6-digit authenticator code and
/// can switch to free text for a recovery code. Restricting the input to
/// digits (as the previous single field did) made recovery codes impossible to
/// enter even though the dialogs advertised them.
class _TwoFactorCodeField extends StatefulWidget {
  const _TwoFactorCodeField({
    required this.controller,
    required this.authenticatorLabel,
    required this.onChanged,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String authenticatorLabel;
  final VoidCallback onChanged;
  final bool autofocus;
  final VoidCallback? onSubmitted;

  @override
  State<_TwoFactorCodeField> createState() => _TwoFactorCodeFieldState();
}

class _TwoFactorCodeFieldState extends State<_TwoFactorCodeField> {
  bool _useRecoveryCode = false;

  void _toggleMode() {
    setState(() => _useRecoveryCode = !_useRecoveryCode);
    widget.controller.clear();
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: widget.controller,
          autofocus: widget.autofocus,
          keyboardType: _useRecoveryCode
              ? TextInputType.text
              : TextInputType.number,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.none,
          maxLength: _useRecoveryCode ? null : 6,
          inputFormatters: _useRecoveryCode
              ? null
              : [FilteringTextInputFormatter.digitsOnly],
          autofillHints: _useRecoveryCode
              ? null
              : const [AutofillHints.oneTimeCode],
          decoration: InputDecoration(
            labelText: _useRecoveryCode
                ? l10n.twoFactorRecoveryCode
                : widget.authenticatorLabel,
            counterText: '',
          ),
          onChanged: (_) => widget.onChanged(),
          onSubmitted: widget.onSubmitted == null
              ? null
              : (_) => widget.onSubmitted!(),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _toggleMode,
          child: Text(
            _useRecoveryCode
                ? l10n.twoFactorUseTotpCode
                : l10n.twoFactorUseRecoveryCode,
          ),
        ),
      ],
    );
  }
}

class _RegenerateRecoveryCodesDialog extends StatefulWidget {
  const _RegenerateRecoveryCodesDialog();

  @override
  State<_RegenerateRecoveryCodesDialog> createState() =>
      _RegenerateRecoveryCodesDialogState();
}

class _RegenerateRecoveryCodesDialogState
    extends State<_RegenerateRecoveryCodesDialog> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;
    Navigator.pop(context, code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.twoFactorRegenerateRecoveryCodes),
      content: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.twoFactorRegenerateDialogDescription),
              const SizedBox(height: 12),
              _TwoFactorCodeField(
                controller: _codeController,
                authenticatorLabel: l10n.twoFactorCurrentCode,
                autofocus: true,
                onChanged: () => setState(() {}),
                onSubmitted: _submit,
              ),
            ],
          ),
        ),
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
              const SizedBox(height: 4),
              FilledButton(
                onPressed: _codeController.text.trim().isEmpty ? null : _submit,
                child: Text(l10n.twoFactorRegenerateRecoveryCodes),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DisableTwoFactorDialog extends StatefulWidget {
  const _DisableTwoFactorDialog();

  @override
  State<_DisableTwoFactorDialog> createState() =>
      _DisableTwoFactorDialogState();
}

class _DisableTwoFactorDialogState extends State<_DisableTwoFactorDialog> {
  final _passwordController = TextEditingController();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _passwordController.text.isNotEmpty &&
      _codeController.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSubmit) return;
    Navigator.pop(context, (
      _passwordController.text,
      _codeController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.twoFactorDisableTitle),
      content: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.twoFactorDisableDialogDescription),
              const SizedBox(height: 16),
              AutofillPasswordField(
                controller: _passwordController,
                label: l10n.twoFactorPasswordToDisable,
                autofocus: true,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              _TwoFactorCodeField(
                controller: _codeController,
                authenticatorLabel: l10n.twoFactorCodeToDisable,
                onChanged: () => setState(() {}),
                onSubmitted: _submit,
              ),
            ],
          ),
        ),
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
              const SizedBox(height: 4),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: _canSubmit ? _submit : null,
                child: Text(l10n.twoFactorDisableConfirm),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
