import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/responsive_page.dart';
import 'package:hodler/features/admin/application/admin_users_cubit.dart';
import 'package:hodler/features/admin/data/admin_service.dart';
import 'package:hodler/features/admin/domain/admin_user.dart';
import 'package:hodler/features/admin/presentation/admin_error_text.dart';
import 'package:hodler/features/admin/presentation/temporary_password_dialog.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Lists the instance's accounts and lets an administrator add users, issue
/// temporary passwords, change roles and delete accounts.
class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key, this.service});

  /// Overrides the registered [AdminService] (used by tests).
  final AdminService? service;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final override = service;
        final cubit = override == null
            ? getIt<AdminUsersCubit>()
            : AdminUsersCubit(override);
        return cubit..load();
      },
      child: const _AdminUsersView(),
    );
  }
}

enum _UserAction { resetPassword, makeAdmin, removeAdmin, delete }

class _AdminUsersView extends StatelessWidget {
  const _AdminUsersView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminUsers),
        leading: IconButton(
          tooltip: l10n.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          BlocBuilder<AdminUsersCubit, AdminUsersState>(
            builder: (context, state) => IconButton(
              key: const Key('adminAddUserButton'),
              tooltip: l10n.adminAddUser,
              icon: const Icon(Icons.person_add_alt_1),
              onPressed: state.busy ? null : () => _addUser(context),
            ),
          ),
        ],
      ),
      body: BlocBuilder<AdminUsersCubit, AdminUsersState>(
        builder: (context, state) {
          if (state.status == AdminUsersStatus.loading && state.users.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == AdminUsersStatus.failure && state.users.isEmpty) {
            return _ErrorView(
              message: localizedAdminError(context, state.error!),
              onRetry: () => context.read<AdminUsersCubit>().load(),
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<AdminUsersCubit>().load(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ResponsivePageBody(
                maxWidth: 900,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: context.spacing.lg),
                    if (state.busy) ...[
                      const LinearProgressIndicator(),
                      SizedBox(height: context.spacing.sm),
                    ],
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: context.glassCard,
                      child: Column(
                        children: [
                          for (var i = 0; i < state.users.length; i++) ...[
                            if (i > 0) const Divider(indent: 16, endIndent: 16),
                            _UserRow(
                              user: state.users[i],
                              enabled: !state.busy,
                              onAction: (action) =>
                                  _onAction(context, state.users[i], action),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: context.spacing.xl),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _addUser(BuildContext context) async {
    final request = await showDialog<({String email, bool isAdmin})>(
      context: context,
      builder: (_) => const _AddUserDialog(),
    );
    if (request == null || !context.mounted) return;

    final result = await context.read<AdminUsersCubit>().createUser(
      email: request.email,
      isAdmin: request.isAdmin,
    );
    if (!context.mounted) return;
    await result.fold(
      (created) => showTemporaryPasswordDialog(
        context,
        email: created.email,
        temporaryPassword: created.temporaryPassword,
      ),
      (error) async => _showError(context, error),
    );
  }

  Future<void> _onAction(
    BuildContext context,
    AdminUser user,
    _UserAction action,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<AdminUsersCubit>();
    switch (action) {
      case _UserAction.resetPassword:
        final confirmed = await _confirm(
          context,
          title: l10n.adminResetPassword,
          message: l10n.adminResetPasswordConfirm(user.email),
          confirmLabel: l10n.adminResetPassword,
        );
        if (!confirmed || !context.mounted) return;
        final result = await cubit.resetPassword(user.id);
        if (!context.mounted) return;
        await result.fold(
          (password) => showTemporaryPasswordDialog(
            context,
            email: user.email,
            temporaryPassword: password,
          ),
          (error) async => _showError(context, error),
        );
      case _UserAction.makeAdmin:
      case _UserAction.removeAdmin:
        final makeAdmin = action == _UserAction.makeAdmin;
        final result = await cubit.setAdmin(user.id, makeAdmin);
        if (!context.mounted) return;
        _report(
          context,
          result,
          makeAdmin ? l10n.adminRoleGranted : l10n.adminRoleRemoved,
        );
      case _UserAction.delete:
        final confirmed = await _confirm(
          context,
          title: l10n.adminDeleteUser,
          message: l10n.adminDeleteUserConfirm(user.email),
          confirmLabel: l10n.delete,
          destructive: true,
        );
        if (!confirmed || !context.mounted) return;
        final result = await cubit.deleteUser(user.id);
        if (!context.mounted) return;
        _report(context, result, l10n.adminUserDeleted);
    }
  }

  void _report(
    BuildContext context,
    Either<bool, String> result,
    String successMessage,
  ) {
    result.fold(
      (_) => _notify(context, successMessage),
      (error) => _showError(context, error),
    );
  }

  void _showError(BuildContext context, String error) =>
      _notify(context, localizedAdminError(context, error), error: true);

  void _notify(BuildContext context, String message, {bool error = false}) {
    if (getIt.isRegistered<NotificationService>()) {
      final notifications = getIt<NotificationService>();
      error
          ? notifications.error(context, message)
          : notifications.success(context, message);
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = false,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final errorColor = Theme.of(dialogContext).colorScheme.error;
        return AlertDialog(
          icon: destructive
              ? Icon(Icons.warning_amber_rounded, color: errorColor)
              : null,
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(backgroundColor: errorColor)
                  : null,
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({
    required this.user,
    required this.enabled,
    required this.onAction,
  });

  final AdminUser user;
  final bool enabled;
  final ValueChanged<_UserAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final initial = user.email.isNotEmpty ? user.email[0].toUpperCase() : '?';

    return Padding(
      padding: context.insets.md,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppThemes.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              initial,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppThemes.primaryTextColor(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: context.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.email,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (user.displayName != null)
                  Text(
                    user.displayName!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                SizedBox(height: context.spacing.xs),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (user.isCurrentUser)
                      _Badge(label: l10n.adminYou, color: AppThemes.primary),
                    if (user.isAdmin)
                      _Badge(
                        label: l10n.adminBadgeAdmin,
                        color: AppThemes.primary,
                      ),
                    if (user.mustChangePassword)
                      _Badge(
                        label: l10n.adminBadgeMustChangePassword,
                        color: AppThemes.negativeColor(context),
                      ),
                    if (user.twoFactorEnabled)
                      _Badge(
                        label: l10n.adminBadgeTwoFactor,
                        color: AppThemes.positiveColor(context),
                      ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<_UserAction>(
            key: Key('adminUserActions-${user.id}'),
            enabled: enabled,
            tooltip: l10n.adminUserActions,
            onSelected: onAction,
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _UserAction.resetPassword,
                child: Text(l10n.adminResetPassword),
              ),
              if (user.isAdmin)
                PopupMenuItem(
                  value: _UserAction.removeAdmin,
                  child: Text(l10n.adminRemoveAdmin),
                )
              else
                PopupMenuItem(
                  value: _UserAction.makeAdmin,
                  child: Text(l10n.adminMakeAdmin),
                ),
              // Administrators delete their own account through the account
              // deletion flow, which asks for their password.
              if (!user.isCurrentUser)
                PopupMenuItem(
                  value: _UserAction.delete,
                  child: Text(
                    l10n.adminDeleteUser,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(context.radii.sm),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: context.insets.lg,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            SizedBox(height: context.spacing.md),
            Text(message, textAlign: TextAlign.center),
            SizedBox(height: context.spacing.lg),
            OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}

class _AddUserDialog extends StatefulWidget {
  const _AddUserDialog();

  @override
  State<_AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<_AddUserDialog> {
  final _emailController = TextEditingController();
  bool _isAdmin = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  bool get _valid {
    final email = _emailController.text.trim();
    final at = email.indexOf('@');
    return at > 0 && at < email.length - 1;
  }

  void _submit() {
    if (!_valid) return;
    Navigator.of(
      context,
    ).pop((email: _emailController.text.trim(), isAdmin: _isAdmin));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.adminAddUser),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.adminAddUserDescription),
            SizedBox(height: context.spacing.lg),
            TextField(
              key: const Key('adminAddUserEmail'),
              controller: _emailController,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l10n.email),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
            SizedBox(height: context.spacing.sm),
            SwitchListTile(
              key: const Key('adminAddUserIsAdmin'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.adminAdministrator),
              subtitle: Text(l10n.adminAdministratorDescription),
              value: _isAdmin,
              onChanged: (value) => setState(() => _isAdmin = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _valid ? _submit : null,
          child: Text(l10n.adminCreateUser),
        ),
      ],
    );
  }
}
