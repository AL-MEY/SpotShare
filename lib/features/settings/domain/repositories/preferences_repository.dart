import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';

abstract interface class PreferencesRepository {
  // Lecture synchrone : les réglages sont chargés en mémoire au démarrage,
  // avant le premier écran (pas de flash du mauvais thème).
  AppPreferences load();

  Future<void> save(AppPreferences preferences);
}
