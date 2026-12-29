import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/desktop/desktop_update_gate.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/biometric/biometric_service.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/responsive_page.dart';
import 'package:hodler/core/widgets/settings_list_item.dart';
import 'package:hodler/core/widgets/settings_section_header.dart';
import 'package:hodler/core/widgets/settings_switch_item.dart';
import 'package:hodler/features/admin/presentation/administration_section.dart';
import 'package:hodler/features/auth/data/two_factor_service.dart';
import 'package:hodler/features/settings/data/account_deletion_service.dart';
import 'package:hodler/features/settings/presentation/widgets/delete_account_dialog.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../../core/application/locale_bloc.dart';
import '../../../core/application/locale_state.dart';
import '../../../core/models/supported_locale.dart';
import '../../auth/application/auth_bloc.dart';
import '../../auth/application/auth_event.dart';
import '../../auth/application/auth_state.dart';
import '../../auth/domain/user.dart';
import '../application/settings_bloc.dart';
import '../application/settings_event.dart';
import '../application/settings_state.dart';
import 'pages/appearance_page.dart';
import 'pages/backup_portfolio_page.dart';
import 'pages/change_password_page.dart';
import 'pages/currency_page.dart';
import 'pages/help_center_page.dart';
import 'pages/language_page.dart';
import 'pages/privacy_policy_page.dart';
import 'pages/profile_details_page.dart';
import 'pages/restore_portfolio_page.dart';
import 'pages/tax_exemption_period_page.dart';
import 'pages/two_factor_auth_page.dart';
import 'widgets/app_version_item.dart';
import 'widgets/community_support_section.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  /// Two columns need roughly 440 px each to keep the rows readable. This is
  /// measured against the content box, not the window, because the page body
  /// is capped and already carries its gutters.
  static const double _twoColumnMinWidth = 900;

  final _biometricService = getIt<BiometricService>();
  bool _biometricLoginEnabled = false;
  bool _biometricLoginSupported = false;
  bool _biometricLoginBusy = false;
  bool _biometricLoginLoading = true;
  String? _biometricAccountKey;
  String _displayCurrency = FiatCurrency.usDollar.longName;
  int _holdingPeriod = 1;

  @override
  void initState() {
    super.initState();
    final currentState = context.read<SettingsBloc>().state;
    if (currentState is SettingsLoaded) {
      _displayCurrency = currentState.displayCurrency.longName;
      _holdingPeriod = currentState.taxExemptionHoldingPeriod;
    }
    _loadSettings();
    _loadBiometricSettings();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadSettings() async {
    context.read<SettingsBloc>().add(const LoadSettings());
  }

  Future<void> _loadBiometricSettings() async {
    final authState = context.read<AuthBloc>().state;
    final accountKey = authState is AuthAuthenticated
        ? authState.accountKey
        : null;
    final supported = await _biometricService.isSupported();
    final enabled =
        accountKey != null && await _biometricService.isEnabledFor(accountKey);
    if (!mounted) return;
    setState(() {
      _biometricAccountKey = accountKey;
      _biometricLoginSupported = supported;
      _biometricLoginEnabled = enabled;
      _biometricLoginLoading = false;
    });
  }

  Future<void> _onBiometricChanged(bool value) async {
    final l10n = AppLocalizations.of(context)!;
    if (_biometricLoginBusy) return;
    setState(() => _biometricLoginBusy = true);

    if (value) {
      final accountKey = _biometricAccountKey;
      final outcome = accountKey == null
          ? BiometricEnableOutcome.failed
          : await _biometricService.enable(
              accountKey: accountKey,
              reason: l10n.biometricLoginEnableReason,
            );
      if (!mounted) return;
      setState(() {
        _biometricLoginEnabled = outcome == BiometricEnableOutcome.enabled;
        _biometricLoginBusy = false;
      });
      switch (outcome) {
        case BiometricEnableOutcome.enabled:
          getIt<NotificationService>().success(
            context,
            l10n.biometricLoginEnabled,
          );
        case BiometricEnableOutcome.unsupported:
          getIt<NotificationService>().error(
            context,
            l10n.biometricLoginUnavailable,
          );
        case BiometricEnableOutcome.cancelled:
          break;
        case BiometricEnableOutcome.failed:
          getIt<NotificationService>().error(
            context,
            l10n.biometricLoginFailed,
          );
      }
      return;
    }

    final accountKey = _biometricAccountKey;
    final removed = accountKey == null
        ? false
        : await _biometricService.disable(accountKey);
    if (!mounted) return;
    setState(() {
      if (removed) {
        _biometricLoginEnabled = false;
      }
      _biometricLoginBusy = false;
    });
    if (removed) {
      getIt<NotificationService>().success(
        context,
        l10n.biometricLoginDisabled,
      );
    } else {
      getIt<NotificationService>().error(context, l10n.biometricLoginFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        leading: IconButton(
          tooltip: l10n.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: ResponsivePageBody(
          // Settings is a reading surface: a 1400 px-wide grid stretches each
          // row into unreadable lines and oversized buttons on large monitors.
          maxWidth: 1080,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              _buildProfileSection(context),
              const SizedBox(height: 16),
              _buildSections(context),
              const SizedBox(height: 24),
              _buildAccountFooter(context),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// Lays the settings cards out as a single column on phones and tablets and
  /// as two independent stacks once the content box is wide enough.
  ///
  /// The columns are not a stretched grid: each card keeps its natural height,
  /// so a section with fewer rows (Security without biometrics on web) does not
  /// leave a blank gap below its last item.
  Widget _buildSections(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final security = _buildSection(context, Icons.security, l10n.security, [
      SettingsListItem(
        icon: Icons.lock,
        title: l10n.changePassword,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
        ),
      ),
      SettingsListItem(
        icon: Icons.verified_user,
        title: l10n.twoFactorAuth,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TwoFactorAuthPage()),
        ),
      ),
      if (!kIsWeb && _biometricService.isAvailableOnPlatform)
        SettingsSwitchItem(
          icon: Icons.fingerprint,
          title: l10n.biometricLogin,
          subtitle: _biometricLoginLoading
              ? null
              : _biometricLoginSupported
              ? l10n.biometricLoginDescription
              : l10n.biometricLoginUnavailable,
          value: _biometricLoginEnabled,
          enabled:
              !_biometricLoginLoading &&
              !_biometricLoginBusy &&
              (_biometricLoginSupported || _biometricLoginEnabled),
          onChanged: _onBiometricChanged,
        ),
      SettingsListItem(
        key: const Key('deleteAccountItem'),
        icon: Icons.delete_forever,
        title: l10n.deleteAccount,
        iconColor: Theme.of(context).colorScheme.error,
        onTap: _deleteAccount,
      ),
    ]);

    final preferences =
        _buildSection(context, Icons.tune, l10n.appPreferences, [
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              final themeName = state is SettingsLoaded
                  ? switch (state.themeMode) {
                      ThemeMode.light => l10n.light,
                      ThemeMode.dark => l10n.dark,
                      ThemeMode.system => l10n.system,
                    }
                  : l10n.dark;
              return SettingsListItem(
                icon: Icons.contrast,
                title: l10n.appearance,
                trailingValue: themeName,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AppearancePage()),
                ),
              );
            },
          ),
          BlocBuilder<LocaleBloc, LocaleState>(
            builder: (context, state) {
              String lang = 'English';
              if (state is LocaleLoaded) {
                final sl = SupportedLocale.fromLocale(state.locale);
                if (sl != null) lang = sl.nativeName;
              }
              return SettingsListItem(
                icon: Icons.language,
                title: l10n.language,
                trailingValue: lang,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LanguagePage()),
                ),
              );
            },
          ),
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              final currency = state is SettingsLoaded
                  ? state.displayCurrency.longName
                  : _displayCurrency;
              return SettingsListItem(
                icon: Icons.attach_money,
                title: l10n.displayCurrency,
                trailingValue: currency,
                onTap: () async {
                  final result = await Navigator.push<String>(
                    context,
                    MaterialPageRoute(builder: (_) => const CurrencyPage()),
                  );
                  if (result != null && mounted) {
                    setState(
                      () => _displayCurrency = FiatCurrencyExtension.fromCode(
                        result,
                      ).longName,
                    );
                  }
                },
              );
            },
          ),
        ]);

    final data = _buildSection(context, Icons.storage, l10n.dataManagement, [
      BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final holdingPeriod = state is SettingsLoaded
              ? state.taxExemptionHoldingPeriod
              : _holdingPeriod;
          final trailing = holdingPeriod < 0
              ? l10n.taxExemptionAlwaysTaxable
              : l10n.taxExemptionPeriodYears(holdingPeriod);
          return SettingsListItem(
            icon: Icons.timer,
            title: l10n.taxExemptionPeriod,
            trailingValue: trailing,
            onTap: () async {
              final result = await Navigator.push<int>(
                context,
                MaterialPageRoute(
                  builder: (_) => const TaxExemptionPeriodPage(),
                ),
              );
              if (result != null && context.mounted) {
                setState(() => _holdingPeriod = result);
                getIt<NotificationService>().success(
                  context,
                  l10n.taxExemptionPeriodUpdated,
                );
              }
            },
          );
        },
      ),
      SettingsListItem(
        icon: Icons.backup,
        title: l10n.backupPortfolio,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BackupPortfolioPage()),
        ),
      ),
      SettingsListItem(
        icon: Icons.restore,
        title: l10n.restorePortfolio,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RestorePortfolioPage()),
        ),
      ),
    ]);

    final support = _buildSection(context, Icons.help, l10n.supportAndLegal, [
      SettingsListItem(
        icon: Icons.help,
        title: l10n.helpCenter,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HelpCenterPage()),
        ),
      ),
      SettingsListItem(
        icon: Icons.policy,
        title: l10n.privacyPolicy,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
        ),
      ),
    ]);

    const community = CommunitySupportSection();
    final desktopUpdates = buildDesktopUpdateSettingsSection();

    return LayoutBuilder(
      builder: (context, constraints) {
        // Only administrators see this card; for everyone else it renders
        // nothing, so it carries its own top gap instead of a stack separator.
        const administration = AdministrationSection(topSpacing: 16);

        if (constraints.maxWidth < _twoColumnMinWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _verticalStack([security, preferences, data, support]),
              administration,
              if (desktopUpdates != null) ...[
                const SizedBox(height: 16),
                desktopUpdates,
              ],
              const SizedBox(height: 16),
              community,
            ],
          );
        }

        // Wide layout: cards are paired into rows whose cards share one height,
        // so the page never shows a hole under the shorter column. The two
        // personal pairs hold similar row counts (3 + 3, then 3 + 2); the
        // instance-wide Administration card spans the full width.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: security),
                  const SizedBox(width: 16),
                  Expanded(child: preferences),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: data),
                  const SizedBox(width: 16),
                  Expanded(child: support),
                ],
              ),
            ),
            if (desktopUpdates != null) ...[
              const SizedBox(height: 16),
              desktopUpdates,
            ],
            administration,
            const SizedBox(height: 16),
            community,
          ],
        );
      },
    );
  }

  /// Deletes the account after the password (and two-factor code) check,
  /// then ends the local session like a logout.
  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context)!;
    final authBloc = context.read<AuthBloc>();
    // The settings route is popped once the session ends, so the confirmation
    // goes to the app-wide messenger that outlives it.
    final messenger = ScaffoldMessenger.of(context);
    final deleted = await showDeleteAccountDialog(
      context,
      service: getIt<AccountDeletionService>(),
      twoFactorEnabledLoader: () async {
        final status = await getIt<TwoFactorService>().getStatus();
        return status.fold((value) => value.totpEnabled, (_) => null);
      },
    );
    if (!deleted) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n.deleteAccountSuccess,
          style: const TextStyle(color: AppThemes.onAccent),
        ),
        backgroundColor: AppThemes.success,
        duration: const Duration(seconds: 5),
      ),
    );
    authBloc.add(LogoutEvent());
  }

  Widget _verticalStack(List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          children[i],
        ],
      ],
    );
  }

  Widget _buildProfileSection(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      buildWhen: (prev, curr) => prev != curr,
      builder: (context, state) {
        final isLoading = state is! SettingsLoaded;
        final l10n = AppLocalizations.of(context)!;
        final user = state is SettingsLoaded
            ? state.user
            : const UserModel(email: '', isAuthenticated: true);
        final displayName = user.displayName ?? user.email;
        final initial = displayName.isNotEmpty
            ? displayName[0].toUpperCase()
            : '?';
        final hasAvatar =
            user.avatarBytes != null && user.avatarBytes!.isNotEmpty;

        return Semantics(
          button: true,
          label: l10n.profileDetails,
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileDetailsPage()),
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: context.glassCard,
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      image: hasAvatar
                          ? DecorationImage(
                              image: MemoryImage(user.avatarBytes!),
                              fit: BoxFit.cover,
                            )
                          : null,
                      color: hasAvatar
                          ? null
                          : AppThemes.primary.withValues(alpha: 0.15),
                    ),
                    child: hasAvatar
                        ? null
                        : Center(
                            child: Text(
                              initial,
                              style: context.theme.textTheme.headlineMedium
                                  ?.copyWith(
                                    color: AppThemes.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isLoading)
                          const LinearProgressIndicator()
                        else ...[
                          Text(
                            user.displayName ?? user.email,
                            style: context.theme.textTheme.titleMedium,
                          ),
                          Text(
                            user.email,
                            style: context.theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppThemes.primary),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSection(
    BuildContext context,
    IconData icon,
    String title,
    List<Widget> children,
  ) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: context.glassCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSectionHeader(icon: icon, title: title),
          const Divider(indent: 16, endIndent: 16),
          ...children,
        ],
      ),
    );
  }

  /// Closes the page with build metadata on the leading edge and the account
  /// action on the trailing edge. The version moved here from Support & Legal
  /// so the two card columns end level, and the logout button keeps its natural
  /// width instead of stretching the full page as if it were the primary action.
  Widget _buildAccountFooter(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(child: AppVersionItem()),
        const SizedBox(width: 16),
        _buildLogoutButton(context),
      ],
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return OutlinedButton(
      onPressed: () => context.read<AuthBloc>()..add(LogoutEvent()),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppThemes.negativeColor(context),
        side: BorderSide(color: AppThemes.error.withValues(alpha: 0.3)),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        minimumSize: const Size(148, 0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        l10n.logout,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }
}
