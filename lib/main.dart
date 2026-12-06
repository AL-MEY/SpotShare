import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/app.dart';
import 'package:spotshare/features/settings/data/repositories/shared_preferences_repository.dart';
import 'package:spotshare/features/settings/presentation/apply_language.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

Future<void> runMainApp(FirebaseOptions firebaseOptions) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  // Réglages lus avant le premier écran : bonne langue et bon thème dès l'ouverture.
  final preferences = SharedPreferencesRepository(
    await SharedPreferences.getInstance(),
  );
  await applyLanguage(preferences.load().language);
  runApp(
    ProviderScope(
      overrides: [preferencesRepositoryProvider.overrideWithValue(preferences)],
      child: TranslationProvider(child: const SpotShareApp()),
    ),
  );
}
