import 'package:flutter/material.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Passe les textes de l'app (slang) dans la langue choisie.
Future<void> applyLanguage(LanguagePreference language) async {
  switch (language) {
    case LanguagePreference.system:
      await LocaleSettings.useDeviceLocale();
    case LanguagePreference.french:
      await LocaleSettings.setLocale(AppLocale.fr);
    case LanguagePreference.english:
      await LocaleSettings.setLocale(AppLocale.en);
  }
}

// Le domaine ne connaît pas Flutter : la traduction en ThemeMode se fait ici.
extension ThemePreferenceMode on ThemePreference {
  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };
}
