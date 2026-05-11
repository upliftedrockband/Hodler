import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/features/settings/domain/settings_error_mapper.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../application/settings_bloc.dart';
import '../../application/settings_event.dart';
import '../../application/settings_state.dart';

class AppearancePage extends StatefulWidget {
  const AppearancePage({super.key});

  @override
  State<AppearancePage> createState() => _AppearancePageState();
}

class _AppearancePageState extends State<AppearancePage> {
  ThemeMode _selectedThemeMode = ThemeMode.dark;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<SettingsBloc>().state;
      if (state is SettingsLoaded) {
        setState(() => _selectedThemeMode = state.themeMode);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notificationService = getIt<NotificationService>();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appearance),
      ),
      body: BlocListener<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is ThemeModeChanged) {
            notificationService.success(context, l10n.themeUpdated);
            Navigator.pop(context);
          } else if (state is SettingsError) {
            notificationService.error(
              context,
              localizedSettingsError(context, state.message),
            );
          }
        },
        child: Padding(
          padding: context.insets.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appearance,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSecondary,
                    ),
              ),
              Gaps.gap24,
              _buildThemeOption(
                context,
                title: l10n.light,
                icon: Icons.light_mode,
                themeMode: ThemeMode.light,
              ),
              Gaps.gap16,
              _buildThemeOption(
                context,
                title: l10n.dark,
                icon: Icons.dark_mode,
                themeMode: ThemeMode.dark,
              ),
              Gaps.gap16,
              _buildThemeOption(
                context,
                title: l10n.system,
                icon: Icons.settings_suggest,
                themeMode: ThemeMode.system,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required String title,
    required IconData icon,
    required ThemeMode themeMode,
  }) {
    final isSelected = _selectedThemeMode == themeMode;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedThemeMode = themeMode;
        });
        context.read<SettingsBloc>().add(ChangeThemeMode(themeMode: themeMode));
      },
      borderRadius: BorderRadius.circular(context.radii.md),
      child: Container(
        padding: context.insets.lg,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.tertiary,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(context.radii.md),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withAlpha(51),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: UiConstants.iconSizeLg,
              ),
            ),
            Gaps.gapW16,
              Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
                size: UiConstants.iconSizeLg,
              ),
          ],
        ),
      ),
    );
  }
}
