import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/widgets/responsive_page.dart';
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
    final state = context.read<SettingsBloc>().state;
    if (state is SettingsLoaded) {
      _selectedThemeMode = state.themeMode;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notificationService = getIt<NotificationService>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appearance)),
      body: BlocListener<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is ThemeModeChanged) {
            notificationService.success(context, l10n.themeUpdated);
            Navigator.pop(context);
          } else if (state is SettingsError) {
            notificationService.error(
                context, localizedSettingsError(context, state.message));
          }
        },
        child: SingleChildScrollView(
          child: ResponsivePageBody(
            maxWidth: 1000,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ResponsiveColumns(
                compactColumns: 1,
                mediumColumns: 3,
                expandedColumns: 3,
                children: [
                  _buildOption(
                      context, l10n.light, Icons.light_mode, ThemeMode.light),
                  _buildOption(
                      context, l10n.dark, Icons.dark_mode, ThemeMode.dark),
                  _buildOption(context, l10n.system, Icons.settings_suggest,
                      ThemeMode.system),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOption(
      BuildContext context, String title, IconData icon, ThemeMode mode) {
    final isSelected = _selectedThemeMode == mode;
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        setState(() => _selectedThemeMode = mode);
        context.read<SettingsBloc>().add(ChangeThemeMode(themeMode: mode));
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? cs.primary : Colors.transparent,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: cs.primary, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.titleSmall),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: cs.primary, size: 24),
          ],
        ),
      ),
    );
  }
}
