import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'widgets/community_support_section.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _biometricService = getIt<BiometricService>();
  bool _biometricLoginEnabled = false;
  bool _biometricLoginSupported = false;
  bool _biometricLoginBusy = false;
  bool _biometricLoginLoading = true;
  String? _biometricAccountKey;
  String _displayCurrency = 'USD';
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
        accountKey != null &&
        supported &&
        await _biometricService.isEnabledFor(accountKey);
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
      final enabled = accountKey == null
          ? false
          : await _biometricService.enable(
              accountKey: accountKey,
              reason: l10n.biometricLoginEnableReason,
            );
      if (!mounted) return;
      setState(() {
        _biometricLoginEnabled = enabled;
        _biometricLoginBusy = false;
      });
      if (enabled) {
        getIt<NotificationService>().success(
          context,
          l10n.biometricLoginEnabled,
        );
      } else {
        getIt<NotificationService>().error(context, l10n.biometricLoginFailed);
      }
      return;
    }

    await _biometricService.disable();
    if (!mounted) return;
    setState(() {
      _biometricLoginEnabled = false;
      _biometricLoginBusy = false;
    });
    getIt<NotificationService>().success(context, l10n.biometricLoginDisabled);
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              _buildProfileSection(context),
              const SizedBox(height: 16),
              ResponsiveColumns(
                spacing: 16,
                children: [
                  _buildSection(context, Icons.security, l10n.security, [
                    SettingsListItem(
                      icon: Icons.lock,
                      title: l10n.changePassword,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChangePasswordPage(),
                        ),
                      ),
                    ),
                    SettingsListItem(
                      icon: Icons.verified_user,
                      title: l10n.twoFactorAuth,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TwoFactorAuthPage(),
                        ),
                      ),
                    ),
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
                          _biometricLoginSupported &&
                          !_biometricLoginLoading &&
                          !_biometricLoginBusy,
                      onChanged: _onBiometricChanged,
                    ),
                  ]),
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
                            MaterialPageRoute(
                              builder: (_) => const AppearancePage(),
                            ),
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
                            MaterialPageRoute(
                              builder: (_) => const LanguagePage(),
                            ),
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
                              MaterialPageRoute(
                                builder: (_) => const CurrencyPage(),
                              ),
                            );
                            if (result != null && mounted) {
                              setState(() => _displayCurrency = result);
                            }
                          },
                        );
                      },
                    ),
                  ]),
                  _buildSection(context, Icons.storage, l10n.dataManagement, [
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
                        MaterialPageRoute(
                          builder: (_) => const BackupPortfolioPage(),
                        ),
                      ),
                    ),
                    SettingsListItem(
                      icon: Icons.restore,
                      title: l10n.restorePortfolio,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RestorePortfolioPage(),
                        ),
                      ),
                    ),
                  ]),
                  _buildSection(context, Icons.help, l10n.supportAndLegal, [
                    SettingsListItem(
                      icon: Icons.help,
                      title: l10n.helpCenter,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HelpCenterPage(),
                        ),
                      ),
                    ),
                    SettingsListItem(
                      icon: Icons.policy,
                      title: l10n.privacyPolicy,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PrivacyPolicyPage(),
                        ),
                      ),
                    ),
                    _buildAppVersionItem(context),
                  ]),
                  const CommunitySupportSection(),
                ],
              ),
              const SizedBox(height: 24),
              _buildLogoutButton(context),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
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

  Widget _buildAppVersionItem(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppThemes.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.info, color: AppThemes.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.appVersion,
              style: context.theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text('1.2.3', style: context.theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => context.read<AuthBloc>()..add(LogoutEvent()),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppThemes.negativeColor(context),
          side: BorderSide(color: AppThemes.error.withValues(alpha: 0.3)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          l10n.logout,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }
}
