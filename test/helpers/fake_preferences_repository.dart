import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/domain/repositories/preferences_repository.dart';

class FakePreferencesRepository implements PreferencesRepository {
  FakePreferencesRepository([this.stored = const AppPreferences()]);

  AppPreferences stored;
  final saved = <AppPreferences>[];

  @override
  AppPreferences load() => stored;

  @override
  Future<void> save(AppPreferences preferences) async {
    stored = preferences;
    saved.add(preferences);
  }
}

// Remplace applyLanguage dans les tests : la langue reste celle choisie par le test.
Future<void> applyTestLanguage(LanguagePreference language) async {}
