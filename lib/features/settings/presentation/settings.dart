import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/widgets/settings_list_item.dart';
import 'package:hodler/core/widgets/settings_section_header.dart';
import 'package:hodler/core/widgets/settings_switch_item.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../../core/application/locale_bloc.dart';
import '../../../core/application/locale_state.dart';
import '../../../core/models/supported_locale.dart';
import '../../../core/widgets/page_wrapper.dart';
import '../../../core/widgets/responsive_max_width.dart';
import '../../auth/application/auth_bloc.dart';
import '../../auth/application/auth_event.dart';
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
import 'pages/two_factor_auth_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _biometricLoginEnabled = true;
  String _displayCurrency = 'USD';
  int _holdingPeriod = 1;
  StreamSubscription? _blocSubscription;

  @override
  void initState() {
    super.initState();
    _blocSubscription = context.read<SettingsBloc>().stream.listen((state) {
      if (!mounted || state is! SettingsLoaded) {
        return;
      }

      final displayCurrency = state.displayCurrency.longName;
      final holdingPeriod = state.taxExemptionHoldingPeriod;
      if (displayCurrency == _displayCurrency && holdingPeriod == _holdingPeriod) {
        return;
      }

      setState(() {
        _displayCurrency = displayCurrency;
        _holdingPeriod = holdingPeriod;
      });
    });
    _loadSettings();
  }

  @override
  void dispose() {
    _blocSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    context.read<SettingsBloc>().add(const LoadSettings(userId: ''));
  }

  @override
  Widget build(BuildContext context) {
    return PageWrapper(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Center(
            child: ResponsiveMaxWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Gaps.gap16,
                  _buildProfileSection(context),
                  Gaps.gap16,
                  _buildPersonalInformationSection(context),
                  Gaps.gap16,
                  _buildSecuritySection(context),
                  Gaps.gap16,
                  _buildAppPreferencesSection(context),
                  Gaps.gap16,
                  _buildDataManagementSection(context),
                  Gaps.gap16,
                  _buildSupportAndLegalSection(context),
                  const SizedBox(height: 32),
                  _buildLogoutButton(context),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context) {
    final state = context.read<SettingsBloc>().state;
    final user = state is SettingsLoaded
        ? state.user
        : const UserModel(email: 'Loading...', isAuthenticated: true);

    return Padding(
      padding: context.insets.hLg,
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              image: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(user.avatarUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
              color: user.avatarUrl == null || user.avatarUrl!.isEmpty
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                  : null,
            ),
            child: user.avatarUrl == null || user.avatarUrl!.isEmpty
                ? Center(
                    child: Text(
                      _avatarInitial(user),
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  )
                : null,
          ),
          Gaps.gapW16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName ?? user.email,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                ),
                Gaps.gap4,
                Text(
                  user.email,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSecondary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInformationSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: context.insets.hLg,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(context.radii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsSectionHeader(
              icon: Icons.person,
              title: l10n.personalInformation,
            ),
            Gaps.gap4,
            SettingsListItem(
              icon: Icons.person,
              title: l10n.profileDetails,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileDetailsPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecuritySection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: context.insets.hLg,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(context.radii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsSectionHeader(
              icon: Icons.security,
              title: l10n.security,
            ),
            Gaps.gap4,
            SettingsListItem(
              icon: Icons.lock,
              title: l10n.changePassword,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ChangePasswordPage(),
                  ),
                );
              },
            ),
            SettingsListItem(
              icon: Icons.verified_user,
              title: l10n.twoFactorAuth,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TwoFactorAuthPage(),
                  ),
                );
              },
            ),
            SettingsSwitchItem(
              icon: Icons.fingerprint,
              title: l10n.biometricLogin,
              value: _biometricLoginEnabled,
              onChanged: (value) {
                setState(() {
                  _biometricLoginEnabled = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppPreferencesSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: context.insets.hLg,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(context.radii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsSectionHeader(
              icon: Icons.tune,
              title: l10n.appPreferences,
            ),
            Gaps.gap4,
            SettingsListItem(
              icon: Icons.contrast,
              title: l10n.appearance,
              trailingValue: l10n.dark,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AppearancePage(),
                  ),
                );
              },
            ),
            BlocBuilder<LocaleBloc, LocaleState>(
              builder: (context, state) {
                String languageName = 'English';
                if (state is LocaleLoaded) {
                  final supportedLocale =
                      SupportedLocale.fromLocale(state.locale);
                  if (supportedLocale != null) {
                    languageName = supportedLocale.nativeName;
                  }
                }

                return SettingsListItem(
                  icon: Icons.language,
                  title: l10n.language,
                  trailingValue: languageName,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LanguagePage(),
                      ),
                    );
                  },
                );
              },
            ),
            SettingsListItem(
              icon: Icons.attach_money,
              title: l10n.displayCurrency,
              trailingValue: _displayCurrency,
              onTap: () async {
                final result = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CurrencyPage(),
                  ),
                );
                if (result != null && mounted) {
                  setState(() {
                    _displayCurrency = result;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataManagementSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: context.insets.hLg,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(context.radii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsSectionHeader(
              icon: Icons.storage,
              title: l10n.dataManagement,
            ),
            Gaps.gap4,
            SettingsListItem(
              icon: Icons.timer,
              title: l10n.taxExemptionPeriod,
              trailingValue: '$_holdingPeriod year${_holdingPeriod == 1 ? '' : 's'}',
            ),
            SettingsListItem(
              icon: Icons.backup,
              title: l10n.backupPortfolio,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BackupPortfolioPage(),
                  ),
                );
              },
            ),
            SettingsListItem(
              icon: Icons.restore,
              title: l10n.restorePortfolio,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RestorePortfolioPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportAndLegalSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: context.insets.hLg,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(context.radii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsSectionHeader(
              icon: Icons.help,
              title: l10n.supportAndLegal,
            ),
            Gaps.gap4,
            SettingsListItem(
              icon: Icons.help,
              title: l10n.helpCenter,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HelpCenterPage(),
                  ),
                );
              },
            ),
            SettingsListItem(
              icon: Icons.policy,
              title: l10n.privacyPolicy,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PrivacyPolicyPage(),
                  ),
                );
              },
            ),
            _buildAppVersionItem(context),
          ],
        ),
      ),
    );
  }

  Widget _buildAppVersionItem(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.spacing.md,
        vertical: context.spacing.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.info,
              color: Theme.of(context).colorScheme.primary,
              size: UiConstants.iconSizeMd,
            ),
          ),
          Gaps.gapW16,
          Expanded(
            child: Text(
              l10n.appVersion,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Text(
            '1.2.3',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSecondary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: context.insets.xl,
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => context.read<AuthBloc>().add(LogoutEvent()),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                Theme.of(context).colorScheme.error.withOpacity(0.2),
            foregroundColor: Theme.of(context).colorScheme.error,
            padding: context.insets.vMd,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.radii.md),
            ),
          ),
          child: Text(
            l10n.logout,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  String _avatarInitial(UserModel user) {
    final name = user.displayName ?? user.email;
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }
}
