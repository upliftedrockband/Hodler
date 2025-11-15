import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
      final languageCode = await _storage.getLanguageCode();
      if (languageCode != null && languageCode.isNotEmpty) {
        emit(LocaleLoaded(locale: Locale(languageCode)));
      } else {
        // Default to English
        emit(const LocaleLoaded(locale: Locale('en')));
      }
    } catch (e) {
      // If there's an error loading, use default locale
      emit(const LocaleLoaded(locale: Locale('en')));
    }
  }

  Future<void> _onChangeLocale(
      ChangeLocale event, Emitter<LocaleState> emit) async {
    try {
      await _storage.setLanguageCode(event.languageCode);
      emit(LocaleLoaded(locale: Locale(event.languageCode)));
    } catch (e) {
      // Keep current locale on error
      if (state is LocaleLoaded) {
        emit(state);
      } else {
        emit(const LocaleLoaded(locale: Locale('en')));
      }
    }
  }

  Future<void> _onClearLocale(
      ClearLocale event, Emitter<LocaleState> emit) async {
    try {
      await _storage.clearLanguageCode();
      emit(const LocaleLoaded(locale: Locale('en')));
    } catch (e) {
      emit(const LocaleLoaded(locale: Locale('en')));
    }
  }
}
