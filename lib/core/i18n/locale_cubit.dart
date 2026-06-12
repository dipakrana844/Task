import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task/core/services/plain_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  final PlainPreferences? _preferences;
  static const _localeKey = 'locale';

  LocaleCubit({PlainPreferences? preferences})
      : _preferences = preferences,
        super(Locale(preferences?.getString(_localeKey) ?? 'en'));

  void toggleLocale() async {
    final newLang = state.languageCode == 'en' ? 'de' : 'en';
    await _preferences?.setString(_localeKey, newLang);
    emit(Locale(newLang));
  }

  void setLocale(Locale locale) async {
    await _preferences?.setString(_localeKey, locale.languageCode);
    emit(locale);
  }
}
