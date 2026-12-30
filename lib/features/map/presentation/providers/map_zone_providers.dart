import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/providers/share_provider.dart';
import 'package:spotshare/core/router/app_link.dart';
import 'package:spotshare/features/map/data/repositories/maplibre_map_zone_repository.dart';
import 'package:spotshare/features/map/domain/entities/map_zone.dart';
import 'package:spotshare/features/map/domain/repositories/map_zone_repository.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

// MapLibre exige un style en https pour télécharger : hosting/map-style.json, sans clé ni donnée privée.
const _zoneStylePath = '/map-style.json';

// De plus loin, la carte montre bien plus que ce qu'une zone peut garder.
const minSuggestionZoom = 12.0;

final mapZoneRepositoryProvider = Provider<MapZoneRepository>((ref) {
  final repository = MapLibreMapZoneRepository(
    styleUrl:
        '${appLink(ref.watch(firebaseProjectIdProvider), _zoneStylePath)}',
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final mapZonesProvider = FutureProvider.autoDispose<List<MapZone>>(
  (ref) => ref.watch(mapZoneRepositoryProvider).zones(),
  retry: (_, _) => null,
);

final viewedMapCenterProvider =
    NotifierProvider.autoDispose<ViewedMapCenter, GeoPosition?>(
      ViewedMapCenter.new,
    );

// Point au centre de la carte, suivi à chaque mouvement (searchAreaProvider ne suit que les grands).
class ViewedMapCenter extends Notifier<GeoPosition?> {
  @override
  GeoPosition? build() => ref.watch(mapCenterProvider).value;

  void follow(GeoPosition center) => state = center;
}

final mapZoneSuggestionHiddenProvider =
    NotifierProvider<MapZoneSuggestionHidden, bool>(
      MapZoneSuggestionHidden.new,
    );

// Proposition refermée sans télécharger : on n'insiste plus jusqu'au prochain lancement.
class MapZoneSuggestionHidden extends Notifier<bool> {
  @override
  bool build() => false;

  void hide() => state = true;
}

// Vrai quand la carte peut proposer de télécharger ce qu'elle montre.
final suggestsMapZoneProvider = Provider.autoDispose<bool>((ref) {
  final preference = ref.watch(
    appPreferencesProvider.select((p) => p.mapDownload),
  );
  if (preference == MapDownloadPreference.never) return false;
  if (ref.watch(mapZoneSuggestionHiddenProvider)) return false;
  if (!(ref.watch(isOnWifiProvider).value ?? false)) return false;
  if (ref.watch(mapZoomProvider) < minSuggestionZoom) return false;
  final center = ref.watch(viewedMapCenterProvider);
  final zones = ref.watch(mapZonesProvider).value;
  if (center == null || zones == null) return false;
  return !zones.any((zone) => zone.covers(center));
});

sealed class MapZoneDownload {
  const MapZoneDownload();
}

final class MapZoneIdle extends MapZoneDownload {
  const MapZoneIdle();
}

final class MapZoneDownloading extends MapZoneDownload {
  const MapZoneDownloading(this.progress);

  final double progress;
}

final class MapZoneFailed extends MapZoneDownload {
  const MapZoneFailed(this.failure);

  final Failure failure;
}

// Gardé en vie : le téléchargement continue si on quitte l'écran.
final mapZoneDownloadProvider =
    NotifierProvider<MapZoneDownloader, MapZoneDownload>(MapZoneDownloader.new);

class MapZoneDownloader extends Notifier<MapZoneDownload> {
  @override
  MapZoneDownload build() => const MapZoneIdle();

  // Un seul téléchargement à la fois.
  Future<void> start({
    required String name,
    required GeoPosition center,
    required double radiusInMeters,
  }) async {
    if (state is MapZoneDownloading) return;
    state = const MapZoneDownloading(0);
    try {
      final progress = ref
          .read(mapZoneRepositoryProvider)
          .download(name: name, center: center, radiusInMeters: radiusInMeters);
      await for (final value in progress) {
        state = MapZoneDownloading(value);
      }
      state = const MapZoneIdle();
      ref.invalidate(mapZonesProvider);
    } on Object catch (error) {
      state = MapZoneFailed(asFailure(error));
    }
  }

  void dismissFailure() {
    if (state is MapZoneFailed) state = const MapZoneIdle();
  }
}

final mapZoneDeletionProvider = NotifierProvider<MapZoneDeletion, Set<int>>(
  MapZoneDeletion.new,
);

// Zones en cours de suppression : MapLibre met quelques secondes à libérer la place.
class MapZoneDeletion extends Notifier<Set<int>> {
  @override
  Set<int> build() => const {};

  Future<void> delete(int id) async {
    state = {...state, id};
    try {
      await ref.read(mapZoneRepositoryProvider).delete(id);
      ref.invalidate(mapZonesProvider);
      await ref.read(mapZonesProvider.future);
    } finally {
      state = {...state}..remove(id);
    }
  }
}
