// Thème choisi : celui du téléphone, clair ou sombre.
enum ThemePreference { system, light, dark }

// Langue choisie : celle du téléphone, français ou anglais.
enum LanguagePreference { system, french, english }

// Quand télécharger à l'avance les photos des spots, pour les voir hors ligne.
enum PhotoDownloadPreference { wifiOnly, always, never }

// La carte propose de télécharger la zone affichée, ou jamais. Rien ne se télécharge sans un appui.
enum MapDownloadPreference { suggest, never }

// Réglages de l'app gardés sur le téléphone (pas dans Firestore).
class AppPreferences {
  const AppPreferences({
    this.theme = ThemePreference.system,
    this.language = LanguagePreference.system,
    this.photoDownload = PhotoDownloadPreference.wifiOnly,
    this.mapDownload = MapDownloadPreference.suggest,
  });

  final ThemePreference theme;
  final LanguagePreference language;
  final PhotoDownloadPreference photoDownload;
  final MapDownloadPreference mapDownload;

  AppPreferences copyWith({
    ThemePreference? theme,
    LanguagePreference? language,
    PhotoDownloadPreference? photoDownload,
    MapDownloadPreference? mapDownload,
  }) => AppPreferences(
    theme: theme ?? this.theme,
    language: language ?? this.language,
    photoDownload: photoDownload ?? this.photoDownload,
    mapDownload: mapDownload ?? this.mapDownload,
  );

  @override
  bool operator ==(Object other) =>
      other is AppPreferences &&
      other.theme == theme &&
      other.language == language &&
      other.photoDownload == photoDownload &&
      other.mapDownload == mapDownload;

  @override
  int get hashCode => Object.hash(theme, language, photoDownload, mapDownload);
}
