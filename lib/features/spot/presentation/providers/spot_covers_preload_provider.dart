import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/collection/list_equals.dart';
import 'package:spotshare/core/images/app_image_cache.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

// Nombre de spots dont on garde la photo : loin des 500 images du cache, pour ne pas en chasser d'autres.
const preloadedCoversCount = 200;

final _savedCoversProvider = StreamProvider.autoDispose<List<String>>(
  (ref) => ref
      .watch(spotRepositoryProvider)
      .watchSavedSpots(limit: preloadedCoversCount)
      .map((spots) => [for (final spot in spots) ?spot.coverImageUrl])
      .distinct(listEquals),
  retry: (_, _) => null,
);

final _mayPreloadProvider = Provider.autoDispose<bool>((ref) {
  final preference = ref.watch(
    appPreferencesProvider.select((p) => p.photoDownload),
  );
  return switch (preference) {
    PhotoDownloadPreference.wifiOnly =>
      ref.watch(isOnWifiProvider).value ?? false,
    PhotoDownloadPreference.always =>
      ref.watch(isOnlineProvider).value ?? false,
    PhotoDownloadPreference.never => false,
  };
});

// Si les Réglages le permettent, télécharge la première photo de chaque spot gardé sur l'appareil : elle s'affichera hors ligne.
// Une à la fois, pour laisser passer les images que l'écran attend.
final spotCoversPreloadProvider = FutureProvider.autoDispose<void>((ref) async {
  if (!ref.watch(_mayPreloadProvider)) return;
  final download = ref.watch(imageDownloaderProvider);
  final urls = await ref.watch(_savedCoversProvider.future);
  for (final url in urls) {
    // Liste changée, réseau perdu ou réglage changé : un nouveau passage a pris le relais.
    if (!ref.mounted) return;
    try {
      await download(url);
    } on Object {
      // Image introuvable ou réseau coupé : on passe à la suivante, le prochain passage réessaiera.
      continue;
    }
  }
}, retry: (_, _) => null);
