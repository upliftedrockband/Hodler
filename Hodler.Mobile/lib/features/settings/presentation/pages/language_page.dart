import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/locale_bloc.dart';
import 'package:hodler/core/application/locale_event.dart';
import 'package:hodler/core/application/locale_state.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/models/supported_locale.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/widgets/flag_icon.dart';
import 'package:hodler/core/widgets/responsive_page.dart';
import 'package:hodler/features/settings/domain/settings_error_mapper.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../application/settings_bloc.dart';
import '../../application/settings_event.dart';
import '../../application/settings_state.dart';

/// The "language updated" confirmation in the newly selected language. The
/// page's own [AppLocalizations] still reflects the previous locale when the
/// change succeeds, so the message would otherwise arrive in the old language.
/// Unknown codes fall back to the default locale.
String languageUpdatedMessage(String languageCode) {
  final locale = AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == languageCode,
  )
      ? Locale(languageCode)
      : Locale(SupportedLocale.defaultLocale.code);
  return lookupAppLocalizations(locale).languageUpdated;
}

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
            context.read<LocaleBloc>().add(
              ChangeLocale(languageCode: state.languageCode),
            );
            // `l10n` still belongs to the previous locale here, so confirm the
            // switch in the language the user just picked.
            notificationService.success(
              context,
              languageUpdatedMessage(state.languageCode),
            );
            Navigator.pop(context);
          } else if (state is SettingsError) {
            notificationService.error(
              context,
              localizedSettingsError(context, state.message),
            );
          }
        },
        child: ResponsivePageBody(
          maxWidth: 1100,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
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
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final useGrid = constraints.maxWidth >= 700;
                          if (!useGrid) {
                            return ListView.separated(
                              padding: const EdgeInsets.only(bottom: 16),
                              itemCount: _filteredLanguages.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) =>
                                  _buildLanguageTile(
                                    context,
                                    _filteredLanguages[index],
                                  ),
                            );
                          }
                          return GridView.builder(
                            padding: const EdgeInsets.only(bottom: 16),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 420,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 4.2,
                                ),
                            itemCount: _filteredLanguages.length,
                            itemBuilder: (context, index) => _buildLanguageTile(
                              context,
                              _filteredLanguages[index],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageTile(BuildContext context, SupportedLocale language) {
    final isSelected = _selectedLanguage == language.code;
    final primary = Theme.of(context).colorScheme.primary;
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
            color: isSelected ? primary : Colors.transparent,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            FlagIcon(countryCode: language.flag, size: 44),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    language.name,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    language.nativeName,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: primary,
                size: UiConstants.iconSizeLg,
              ),
          ],
        ),
      ),
    );
  }
}
