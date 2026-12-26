import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/domain/repositories/preferences_repository.dart';
import 'package:spotshare/features/settings/presentation/apply_language.dart';

// Remplacé dans main.dart : SharedPreferences s'ouvre de façon asynchrone, avant runApp.
final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => throw UnimplementedError(
    'preferencesRepositoryProvider doit être remplacé au démarrage',
  ),
);

// Vrai seulement dans le flavor dev (main_dev.dart).
final showDebugToolsProvider = Provider<bool>((ref) => false);

typedef LanguageApplier = Future<void> Function(LanguagePreference language);

// Remplaçable dans les tests.
final languageApplierProvider = Provider<LanguageApplier>(
  (ref) => applyLanguage,
);

final appPreferencesProvider =
    NotifierProvider<AppPreferencesController, AppPreferences>(
      AppPreferencesController.new,
    );

class AppPreferencesController extends Notifier<AppPreferences> {
  @override
  AppPreferences build() => ref.read(preferencesRepositoryProvider).load();

  // L'écran change tout de suite, l'écriture sur le téléphone suit.
  Future<void> setTheme(ThemePreference theme) =>
      _update(state.copyWith(theme: theme));

  Future<void> setLanguage(LanguagePreference language) async {
    await ref.read(languageApplierProvider)(language);
    await _update(state.copyWith(language: language));
  }

  Future<void> setPhotoDownload(PhotoDownloadPreference photoDownload) =>
      _update(state.copyWith(photoDownload: photoDownload));

  Future<void> setMapDownload(MapDownloadPreference mapDownload) =>
      _update(state.copyWith(mapDownload: mapDownload));

  Future<void> _update(AppPreferences preferences) async {
    if (preferences == state) return;
    state = preferences;
    await ref.read(preferencesRepositoryProvider).save(preferences);
  }
}
