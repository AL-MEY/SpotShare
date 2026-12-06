import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';

import '../../../../helpers/fake_preferences_repository.dart';

void main() {
  late FakePreferencesRepository repository;
  late List<LanguagePreference> applied;
  late ProviderContainer container;

  setUp(() {
    repository = FakePreferencesRepository(
      const AppPreferences(theme: ThemePreference.light),
    );
    applied = [];
    container = ProviderContainer(
      overrides: [
        preferencesRepositoryProvider.overrideWithValue(repository),
        languageApplierProvider.overrideWithValue(
          (language) async => applied.add(language),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  AppPreferencesController controller() =>
      container.read(appPreferencesProvider.notifier);

  test('part des réglages enregistrés', () {
    expect(
      container.read(appPreferencesProvider),
      const AppPreferences(theme: ThemePreference.light),
    );
  });

  test('changer le thème le garde sur le téléphone', () async {
    await controller().setTheme(ThemePreference.dark);

    expect(container.read(appPreferencesProvider).theme, ThemePreference.dark);
    expect(repository.stored.theme, ThemePreference.dark);
  });

  test('changer la langue l’applique aux textes puis la garde', () async {
    await controller().setLanguage(LanguagePreference.english);

    expect(applied, [LanguagePreference.english]);
    expect(repository.stored.language, LanguagePreference.english);
  });

  test('reprendre le même thème n’écrit rien', () async {
    await controller().setTheme(ThemePreference.light);

    expect(repository.saved, isEmpty);
  });
}
