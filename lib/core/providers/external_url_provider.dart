import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

// Ouvre un lien dans une autre application (Plans, Google Maps).
// Surchargé en test pour vérifier le lien sans quitter l'app.
final externalUrlLauncherProvider = Provider<Future<bool> Function(Uri url)>(
  (ref) =>
      (url) => launchUrl(url, mode: LaunchMode.externalApplication),
);
