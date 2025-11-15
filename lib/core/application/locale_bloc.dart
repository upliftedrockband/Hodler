import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'locale_event.dart';
import 'locale_state.dart';

class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _languageKey = 'selected_language';

  LocaleBloc() : super(const LocaleInitial()) {
    on<LoadLocale>(_onLoadLocale);
    on<ChangeLocale>(_onChangeLocale);
    on<ClearLocale>(_onClearLocale);
  }

  Future<void> _onLoadLocale(
      LoadLocale event, Emitter<LocaleState> emit) async {
    try {
      final languageCode = await _storage.read(key: _languageKey);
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
      await _storage.write(key: _languageKey, value: event.languageCode);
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
      await _storage.delete(key: _languageKey);
      emit(const LocaleLoaded(locale: Locale('en')));
    } catch (e) {
      emit(const LocaleLoaded(locale: Locale('en')));
    }
  }
}
