import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/features/settings/data/repositories/shared_preferences_repository.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';

void main() {
  Future<SharedPreferencesRepository> repositoryWith(
    Map<String, Object> values,
  ) async {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferencesRepository(await SharedPreferences.getInstance());
  }

  test('sans réglage enregistré : thème et langue du téléphone', () async {
    final repository = await repositoryWith({});

    expect(repository.load(), const AppPreferences());
  });

  test('enregistre puis relit les choix', () async {
    final repository = await repositoryWith({});
    const chosen = AppPreferences(
      theme: ThemePreference.dark,
      language: LanguagePreference.english,
      photoDownload: PhotoDownloadPreference.always,
      mapDownload: MapDownloadPreference.never,
    );

    await repository.save(chosen);

    expect(repository.load(), chosen);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SharedPreferencesRepository.themeKey), 'dark');
  });

  test('une valeur inconnue revient au choix « système »', () async {
    final repository = await repositoryWith({
      SharedPreferencesRepository.themeKey: 'sepia',
      SharedPreferencesRepository.languageKey: 'french',
    });

    expect(
      repository.load(),
      const AppPreferences(language: LanguagePreference.french),
    );
  });
}
