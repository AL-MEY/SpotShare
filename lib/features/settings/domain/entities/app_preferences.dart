// Thème choisi : celui du téléphone, clair ou sombre.
enum ThemePreference { system, light, dark }

// Langue choisie : celle du téléphone, français ou anglais.
enum LanguagePreference { system, french, english }

// Réglages de l'app gardés sur le téléphone (pas dans Firestore).
class AppPreferences {
  const AppPreferences({
    this.theme = ThemePreference.system,
    this.language = LanguagePreference.system,
  });

  final ThemePreference theme;
  final LanguagePreference language;

  AppPreferences copyWith({
    ThemePreference? theme,
    LanguagePreference? language,
  }) => AppPreferences(
    theme: theme ?? this.theme,
    language: language ?? this.language,
  );

  @override
  bool operator ==(Object other) =>
      other is AppPreferences &&
      other.theme == theme &&
      other.language == language;

  @override
  int get hashCode => Object.hash(theme, language);
}
