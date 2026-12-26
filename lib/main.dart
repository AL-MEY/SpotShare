import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/app.dart';
import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/core/images/app_image_cache.dart';
import 'package:spotshare/features/settings/data/repositories/shared_preferences_repository.dart';
import 'package:spotshare/features/settings/presentation/apply_language.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

Future<void> runMainApp(
  FirebaseOptions firebaseOptions, {
  bool showDebugTools = false,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  _sendErrorsToCrashlytics();
  useAppImageCache();
  // Réglages lus avant le premier écran : bonne langue et bon thème dès l'ouverture.
  final preferences = SharedPreferencesRepository(
    await SharedPreferences.getInstance(),
  );
  await applyLanguage(preferences.load().language);
  runApp(
    ProviderScope(
      overrides: [
        preferencesRepositoryProvider.overrideWithValue(preferences),
        showDebugToolsProvider.overrideWithValue(showDebugTools),
      ],
      child: TranslationProvider(child: const SpotShareApp()),
    ),
  );
}

void _sendErrorsToCrashlytics() {
  final crashlytics = FirebaseCrashlytics.instance;
  FlutterError.onError = (details) => details.silent
      ? FlutterError.presentError(details)
      : crashlytics.recordFlutterFatalError(details);
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true);
    return true;
  };
  onUnknownFailure = crashlytics.recordError;
}
