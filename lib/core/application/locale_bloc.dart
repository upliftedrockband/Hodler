import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/supported_locale.dart';
import '../services/locale_storage_service.dart';
import 'locale_event.dart';
import 'locale_state.dart';

class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  final LocaleStorageService _storage;

  LocaleBloc(this._storage) : super(const LocaleInitial()) {
    on<LoadLocale>(_onLoadLocale);
    on<ChangeLocale>(_onChangeLocale);
    on<ClearLocale>(_onClearLocale);
  }

  Future<void> _onLoadLocale(
      LoadLocale event, Emitter<LocaleState> emit) async {
    try {
      final supportedLocale = await _storage.getLocale();
      if (supportedLocale != null) {
        emit(LocaleLoaded(locale: supportedLocale.locale));
      } else {
        // Default to English
        emit(LocaleLoaded(locale: SupportedLocale.defaultLocale.locale));
      }
    } catch (e) {
      // If there's an error loading, use default locale
      emit(LocaleLoaded(locale: SupportedLocale.defaultLocale.locale));
    }
  }

  Future<void> _onChangeLocale(
      ChangeLocale event, Emitter<LocaleState> emit) async {
    // Validate that the language code is supported
    final supportedLocale = SupportedLocale.fromCode(event.languageCode);
    if (supportedLocale == null) {
      // Invalid language code, keep current locale
      return;
    }

    try {
      await _storage.setLocale(supportedLocale);
      emit(LocaleLoaded(locale: supportedLocale.locale));
    } catch (e) {
      // Keep current locale on error - no state change will prevent UI update
      // The state remains unchanged, so no notification to listeners
    }
  }

  Future<void> _onClearLocale(
      ClearLocale event, Emitter<LocaleState> emit) async {
    try {
      await _storage.clearLocale();
      emit(LocaleLoaded(locale: SupportedLocale.defaultLocale.locale));
    } catch (e) {
      emit(LocaleLoaded(locale: SupportedLocale.defaultLocale.locale));
    }
  }
}
