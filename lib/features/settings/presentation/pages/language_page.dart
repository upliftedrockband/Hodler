import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/locale_bloc.dart';
import 'package:hodler/core/application/locale_event.dart';
import 'package:hodler/core/application/locale_state.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/models/supported_locale.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/features/settings/domain/settings_error_mapper.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../application/settings_bloc.dart';
import '../../application/settings_event.dart';
import '../../application/settings_state.dart';

class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  String _selectedLanguage = SupportedLocale.defaultLocale.code;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<SupportedLocale> get _filteredLanguages {
    if (_searchQuery.isEmpty) return SupportedLocale.values;
    return SupportedLocale.values.where((locale) {
      final query = _searchQuery.toLowerCase();
      return locale.name.toLowerCase().contains(query) ||
          locale.nativeName.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<LocaleBloc>().state;
      if (state is LocaleLoaded) {
        setState(() => _selectedLanguage = state.locale.languageCode);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notificationService = NotificationService();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.language)),
      body: BlocListener<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is LanguageChanged) {
            context.read<LocaleBloc>().add(ChangeLocale(languageCode: state.languageCode));
            notificationService.success(context, l10n.languageUpdated);
            Navigator.pop(context);
          } else if (state is SettingsError) {
            notificationService.error(context, localizedSettingsError(context, state.message));
          }
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: l10n.searchLanguages,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: _filteredLanguages.isEmpty
                  ? Center(child: Text(l10n.noLanguagesFound))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredLanguages.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final language = _filteredLanguages[index];
                        final isSelected = _selectedLanguage == language.code;
                        return InkWell(
                          onTap: () {
                            setState(() => _selectedLanguage = language.code);
                            context.read<SettingsBloc>().add(
                                  ChangeLanguage(languageCode: language.code),
                                );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.white.withValues(alpha: 0.1),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      language.flag,
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(language.name,
                                          style: Theme.of(context).textTheme.titleSmall),
                                      Text(language.nativeName,
                                          style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  Icon(Icons.check_circle,
                                      color: Theme.of(context).colorScheme.primary,
                                      size: UiConstants.iconSizeLg),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}