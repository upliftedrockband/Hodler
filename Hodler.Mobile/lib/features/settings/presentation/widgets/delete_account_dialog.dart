import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/features/auth/presentation/widgets/autofill_password_field.dart';
import 'package:hodler/features/settings/data/account_deletion_service.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Asks for the password (and the two-factor code when the account uses one)
/// and deletes the account. Resolves to true once the server confirmed the
/// deletion; the caller then ends the local session.
Future<bool> showDeleteAccountDialog(
  BuildContext context, {
  required AccountDeletionService service,
  required Future<bool?> Function() twoFactorEnabledLoader,
}) async {
  final deleted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => DeleteAccountDialog(
      service: service,
      twoFactorEnabledLoader: twoFactorEnabledLoader,
    ),
  );
  return deleted ?? false;
}

class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({
    super.key,
    required this.service,
    required this.twoFactorEnabledLoader,
  });

  final AccountDeletionService service;

  /// Whether the account has two-factor sign-in. Null means the status could
  /// not be read; the code field is then offered as optional.
  final Future<bool?> Function() twoFactorEnabledLoader;

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _passwordController = TextEditingController();
  final _codeController = TextEditingController();
  bool _loadingStatus = true;
  bool? _twoFactorEnabled;
  bool _deleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    bool? enabled;
    try {
      enabled = await widget.twoFactorEnabledLoader();
    } catch (_) {
      enabled = null;
    }
    if (!mounted) return;
    setState(() {
      _twoFactorEnabled = enabled;
      _loadingStatus = false;
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  bool get _showCodeField => _twoFactorEnabled != false;

  bool get _canSubmit =>
      !_loadingStatus &&
      !_deleting &&
      _passwordController.text.isNotEmpty &&
      (_twoFactorEnabled != true || _codeController.text.trim().isNotEmpty);

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() {
      _deleting = true;
      _error = null;
    });
    final result = await widget.service.deleteAccount(
      password: _passwordController.text,
      twoFactorCode: _showCodeField ? _codeController.text : null,
    );
    if (!mounted) return;
    result.fold((_) => Navigator.of(context).pop(true), (error) {
      setState(() {
        _deleting = false;
        _error = error;
      });
    });
  }

  String _errorText(AppLocalizations l10n, String error) {
    switch (error) {
      case AccountDeletionErrorKeys.invalidCredentials:
        return l10n.deleteAccountInvalidCredentials;
      case AccountDeletionErrorKeys.tooManyAttempts:
        return l10n.twoFactorTooManyAttempts;
      case AccountDeletionErrorKeys.failed:
        return l10n.deleteAccountFailed;
      default:
        // A plain-text reason from the server, such as the last-admin rule.
        return error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = Theme.of(context).colorScheme.error;
    return AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: error),
      title: Text(l10n.deleteAccountTitle),
      content: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.deleteAccountDescription),
              SizedBox(height: context.spacing.lg),
              AutofillPasswordField(
                controller: _passwordController,
                label: l10n.password,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                onSubmitted: _submit,
              ),
              if (_loadingStatus) ...[
                SizedBox(height: context.spacing.md),
                const LinearProgressIndicator(),
              ] else if (_showCodeField) ...[
                SizedBox(height: context.spacing.md),
                TextField(
                  key: const Key('deleteAccountCodeField'),
                  controller: _codeController,
                  autocorrect: false,
                  enableSuggestions: false,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: _twoFactorEnabled == true
                        ? l10n.deleteAccountTwoFactorCode
                        : l10n.deleteAccountTwoFactorCodeOptional,
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _submit(),
                ),
              ],
              if (_error != null) ...[
                SizedBox(height: context.spacing.md),
                Text(
                  _errorText(l10n, _error!),
                  key: const Key('deleteAccountError'),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: error),
                ),
              ],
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
                onPressed: _deleting
                    ? null
                    : () => Navigator.of(context).pop(false),
                child: Text(l10n.cancel),
              ),
              const SizedBox(height: 4),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: error),
                onPressed: _canSubmit ? _submit : null,
                child: _deleting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.deleteAccountConfirm),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
