import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/constants/ui_constants.dart';
import 'package:identity_demo/core/theme/app_theme_extensions.dart';
import '../../../core/application/locale_bloc.dart';
import '../../../core/application/locale_event.dart';
import '../../application/settings_bloc.dart';
import '../../application/settings_event.dart';
import '../../application/settings_state.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  String _selectedLanguage = 'en';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _languages = [
    {'code': 'en', 'name': 'English', 'nativeName': 'English', 'flag': '🇬🇧'},
    {'code': 'de', 'name': 'German', 'nativeName': 'Deutsch', 'flag': '🇩🇪'},
    {'code': 'es', 'name': 'Spanish', 'nativeName': 'Español', 'flag': '🇪🇸'},
    {'code': 'fa', 'name': 'Persian', 'nativeName': 'فارسی', 'flag': '🇮🇷'},
    {'code': 'ar', 'name': 'Arabic', 'nativeName': 'العربية', 'flag': '🇪🇬'},
  ];

  List<Map<String, String>> get _filteredLanguages {
    if (_searchQuery.isEmpty) {
      return _languages;
    }
    return _languages.where((language) {
      final name = language['name']!.toLowerCase();
      final nativeName = language['nativeName']!.toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || nativeName.contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Get current locale from bloc
    final localeBloc = context.read<LocaleBloc>();
    if (localeBloc.state is LocaleLoaded) {
      _selectedLanguage = (localeBloc.state as LocaleLoaded).locale.languageCode;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return BlocProvider(
      create: (context) => SettingsBloc(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.language),
        ),
        body: BlocListener<SettingsBloc, SettingsState>(
          listener: (context, state) {
            if (state is LanguageChanged) {
              // Update locale bloc
              context.read<LocaleBloc>().add(
                    ChangeLocale(languageCode: state.languageCode),
                  );
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.languageUpdated)),
              );
              Navigator.pop(context);
            } else if (state is SettingsError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${l10n.error.replaceAll('{message}', state.message)}')),
              );
            }
          },
          child: Column(
            children: [
              Padding(
                padding: context.insets.hLg.copyWith(
                  top: context.spacing.md,
                  bottom: context.spacing.md,
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchLanguages,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radii.md),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radii.md),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radii.md),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              Expanded(
                child: _filteredLanguages.isEmpty
                    ? Center(
                        child: Text(
                          l10n.noLanguagesFound,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color:
                                    Theme.of(context).colorScheme.onSecondary,
                              ),
                        ),
                      )
                    : ListView.separated(
                        padding: context.insets.hLg.copyWith(
                          bottom: context.spacing.lg,
                        ),
                        itemCount: _filteredLanguages.length,
                        separatorBuilder: (context, index) => Gaps.gap8,
                        itemBuilder: (context, index) {
                          final language = _filteredLanguages[index];
                          final isSelected =
                              _selectedLanguage == language['code'];

                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedLanguage = language['code']!;
                              });
                              context.read<SettingsBloc>().add(
                                    ChangeLanguage(
                                        languageCode: language['code']!),
                                  );
                            },
                            borderRadius:
                                BorderRadius.circular(context.radii.md),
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
                                borderRadius:
                                    BorderRadius.circular(context.radii.md),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    language['flag']!,
                                    style: const TextStyle(fontSize: 32),
                                  ),
                                  Gaps.gapW16,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          language['name']!,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        Gaps.gap4,
                                        Text(
                                          language['nativeName']!,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSecondary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_circle,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      size: UiConstants.iconSizeLg,
                                    ),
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
      ),
    );
  }
}
