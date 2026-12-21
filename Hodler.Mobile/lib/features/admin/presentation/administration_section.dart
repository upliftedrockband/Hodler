import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/core/utils/access_token_roles.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/settings_list_item.dart';
import 'package:hodler/core/widgets/settings_section_header.dart';
import 'package:hodler/core/widgets/settings_switch_item.dart';
import 'package:hodler/features/admin/application/instance_settings_cubit.dart';
import 'package:hodler/features/admin/data/admin_service.dart';
import 'package:hodler/features/admin/presentation/admin_error_text.dart';
import 'package:hodler/features/admin/presentation/admin_users_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Reads the stored access token through the app container. Trees built
/// without dependency injection (widget tests, previews) have no session.
Future<String?> loadStoredAccessToken() async {
  if (!getIt.isRegistered<TokenStorageService>()) return null;
  return getIt<TokenStorageService>().getAccessToken();
}

/// The settings card for administrators: user management and the instance
/// switches.
///
/// It renders nothing unless the current access token carries the Admin
/// role. That only hides the controls; the server authorizes every admin
/// request on its own and answers 403 for anyone else.
class AdministrationSection extends StatefulWidget {
  const AdministrationSection({
    super.key,
    this.accessTokenLoader = loadStoredAccessToken,
    this.service,
    this.topSpacing = 0,
  });

  final Future<String?> Function() accessTokenLoader;

  /// Overrides the registered [AdminService] (used by tests).
  final AdminService? service;

  /// Space above the card when it is shown, so a hidden section leaves no gap
  /// in the settings column.
  final double topSpacing;

  @override
  State<AdministrationSection> createState() => _AdministrationSectionState();
}

class _AdministrationSectionState extends State<AdministrationSection> {
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _resolveRole();
  }

  Future<void> _resolveRole() async {
    String? token;
    try {
      token = await widget.accessTokenLoader();
    } catch (_) {
      token = null;
    }
    final isAdmin = isAdminFromAccessToken(token);
    if (!mounted || isAdmin == _isAdmin) return;
    setState(() => _isAdmin = isAdmin);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdmin) return const SizedBox.shrink();

    final override = widget.service;
    return BlocProvider(
      create: (_) {
        final cubit = override == null
            ? getIt<InstanceSettingsCubit>()
            : InstanceSettingsCubit(override);
        return cubit..load();
      },
      child: Padding(
        padding: EdgeInsets.only(top: widget.topSpacing),
        child: _AdministrationCard(service: override),
      ),
    );
  }
}

class _AdministrationCard extends StatelessWidget {
  const _AdministrationCard({required this.service});

  /// Passed through to the users page; null uses the registered service.
  final AdminService? service;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final users = SettingsListItem(
      icon: Icons.group,
      title: l10n.adminUsers,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AdminUsersPage(service: service)),
      ),
    );
    final feeds = BlocBuilder<InstanceSettingsCubit, InstanceSettingsState>(
      builder: (context, state) {
        final settings = state.settings;
        final loadFailed = settings == null && state.error != null;
        return SettingsSwitchItem(
          icon: Icons.newspaper,
          title: l10n.adminMarketFeeds,
          subtitle: loadFailed
              ? localizedAdminError(context, state.error!)
              : l10n.adminMarketFeedsDescription,
          value: settings?.marketFeedsEnabled ?? false,
          enabled: settings != null && !state.loading && !state.saving,
          onChanged: (value) => _setMarketFeeds(context, value),
        );
      },
    );

    return Container(
      key: const Key('administrationSection'),
      padding: const EdgeInsets.all(4),
      decoration: context.glassCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSectionHeader(
            icon: Icons.admin_panel_settings,
            title: l10n.administration,
          ),
          const Divider(indent: 16, endIndent: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              // The card spans the settings page width on large screens; its
              // two rows sit side by side there so the card stays a band
              // instead of a tall stack.
              if (constraints.maxWidth < 640) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [users, feeds],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: users),
                    VerticalDivider(
                      width: 1,
                      indent: 8,
                      endIndent: 8,
                      color: Theme.of(context).dividerColor,
                    ),
                    Expanded(child: feeds),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _setMarketFeeds(BuildContext context, bool value) async {
    final error = await context
        .read<InstanceSettingsCubit>()
        .setMarketFeedsEnabled(value);
    if (error == null || !context.mounted) return;
    if (getIt.isRegistered<NotificationService>()) {
      getIt<NotificationService>().error(
        context,
        localizedAdminError(context, error),
      );
    }
  }
}
