import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/domain/repositories/preferences_repository.dart';

// Réglages stockés en clé / valeur sur le téléphone : le nom de l'enum en texte.
class SharedPreferencesRepository implements PreferencesRepository {
  const SharedPreferencesRepository(this._prefs);

  static const themeKey = 'settings.theme';
  static const languageKey = 'settings.language';

  final SharedPreferences _prefs;

  @override
  AppPreferences load() => AppPreferences(
    theme: _byName(ThemePreference.values, _prefs.getString(themeKey)),
    language: _byName(LanguagePreference.values, _prefs.getString(languageKey)),
  );

  @override
  Future<void> save(AppPreferences preferences) async {
    await _prefs.setString(themeKey, preferences.theme.name);
    await _prefs.setString(languageKey, preferences.language.name);
  }

  // Valeur absente ou inconnue (ancienne version de l'app) : le premier choix, « système ».
  static T _byName<T extends Enum>(List<T> values, String? name) =>
      values.firstWhere((v) => v.name == name, orElse: () => values.first);
}
