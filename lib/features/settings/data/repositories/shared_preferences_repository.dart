import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/domain/repositories/preferences_repository.dart';

// Réglages stockés en clé / valeur sur le téléphone : le nom de l'enum en texte.
class SharedPreferencesRepository implements PreferencesRepository {
  const SharedPreferencesRepository(this._prefs);

  static const themeKey = 'settings.theme';
  static const languageKey = 'settings.language';
  static const photoDownloadKey = 'settings.photoDownload';
  static const mapDownloadKey = 'settings.mapDownload';

  final SharedPreferences _prefs;

  @override
  AppPreferences load() => AppPreferences(
    theme: _byName(ThemePreference.values, _prefs.getString(themeKey)),
    language: _byName(LanguagePreference.values, _prefs.getString(languageKey)),
    photoDownload: _byName(
      PhotoDownloadPreference.values,
      _prefs.getString(photoDownloadKey),
    ),
    mapDownload: _byName(
      MapDownloadPreference.values,
      _prefs.getString(mapDownloadKey),
    ),
  );

  @override
  Future<void> save(AppPreferences preferences) async {
    await _prefs.setString(themeKey, preferences.theme.name);
    await _prefs.setString(languageKey, preferences.language.name);
    await _prefs.setString(photoDownloadKey, preferences.photoDownload.name);
    await _prefs.setString(mapDownloadKey, preferences.mapDownload.name);
  }

  // Valeur absente ou inconnue (ancienne version de l'app) : le premier choix.
  static T _byName<T extends Enum>(List<T> values, String? name) =>
      values.firstWhere((v) => v.name == name, orElse: () => values.first);
}
