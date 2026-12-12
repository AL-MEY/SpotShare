import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/map/data/repositories/geolocator_location_repository.dart';
import 'package:spotshare/features/map/domain/entities/map_marker.dart';
import 'package:spotshare/features/map/domain/entities/place_spots_sort.dart';
import 'package:spotshare/features/map/domain/entities/search_area.dart';
import 'package:spotshare/features/map/domain/repositories/location_repository.dart';
import 'package:spotshare/features/map/domain/usecases/choose_cluster_tap.dart';
import 'package:spotshare/features/map/domain/usecases/cluster_spots.dart';
import 'package:spotshare/features/map/domain/usecases/filter_spots.dart';
import 'package:spotshare/features/map/domain/usecases/get_current_position.dart';
import 'package:spotshare/features/map/domain/usecases/search_area_for.dart';
import 'package:spotshare/features/map/domain/usecases/sort_spots.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_map.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

// Centre de repli tant que la position est inconnue ou refusée : Paris.
const defaultMapCenter = GeoPosition(latitude: 48.8566, longitude: 2.3522);

const initialMapZoom = 16.0;

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => GeolocatorLocationRepository(GeolocatorPlatform.instance),
);

final getCurrentPositionProvider = Provider(
  (ref) => GetCurrentPosition(ref.watch(locationRepositoryProvider)),
);

final clusterSpotsProvider = Provider((ref) => const ClusterSpots());

final filterSpotsProvider = Provider((ref) => const FilterSpots());

final searchAreaForProvider = Provider((ref) => const SearchAreaFor());

final chooseClusterTapProvider = Provider((ref) => const ChooseClusterTap());

final sortSpotsProvider = Provider((ref) => const SortSpots());

// Position de l'utilisateur ; en erreur si la localisation est refusée ou coupée.
final userPositionProvider = FutureProvider.autoDispose<GeoPosition>(
  (ref) => ref.watch(getCurrentPositionProvider)(),
  // Pas de relance auto de Riverpod : l'erreur s'affiche tout de suite.
  retry: (_, _) => null,
);

final mapCenterProvider = FutureProvider.autoDispose<GeoPosition>((ref) async {
  try {
    return await ref.watch(userPositionProvider.future);
  } on Failure {
    return defaultMapCenter;
  }
});

final movedSearchAreaProvider =
    NotifierProvider.autoDispose<MovedSearchArea, SearchArea?>(
      MovedSearchArea.new,
    );

// Zone choisie en déplaçant la carte ; null tant qu'on regarde autour du centre initial.
class MovedSearchArea extends Notifier<SearchArea?> {
  @override
  SearchArea? build() => null;

  // Appelé à la fin de chaque mouvement de caméra : ne change la zone que si la carte montre autre chose.
  void follow(GeoPosition center, {required double zoom}) {
    final loaded = state ?? _initialArea();
    if (loaded == null) return;
    final areaFor = ref.read(searchAreaForProvider);
    final shown = areaFor(center, zoom: zoom);
    if (areaFor.isStale(loaded: loaded, shown: shown)) state = shown;
  }

  void reset() => state = null;

  // Zone de départ, autour du centre initial ; null tant que ce centre n'est pas connu.
  SearchArea? _initialArea() {
    final center = ref.read(mapCenterProvider).value;
    if (center == null) return null;
    return SearchArea(
      center: center,
      radiusInMeters: SearchAreaFor.minRadiusInMeters,
    );
  }
}

// Zone dans laquelle on cherche : celle de la carte si elle a bougé, sinon autour du centre initial.
final searchAreaProvider = FutureProvider.autoDispose<SearchArea>((ref) async {
  final moved = ref.watch(movedSearchAreaProvider);
  if (moved != null) return moved;
  return SearchArea(
    center: await ref.watch(mapCenterProvider.future),
    radiusInMeters: SearchAreaFor.minRadiusInMeters,
  );
});

final nearbySpotsProvider = StreamProvider.autoDispose<List<Spot>>((
  ref,
) async* {
  final area = await ref.watch(searchAreaProvider.future);
  yield* ref
      .watch(spotRepositoryProvider)
      .watchNearbySpots(area.center, radiusInMeters: area.radiusInMeters);
}, retry: (_, _) => null);

final mapCategoryFilterProvider =
    NotifierProvider.autoDispose<MapCategoryFilter, SpotCategory?>(
      MapCategoryFilter.new,
    );

class MapCategoryFilter extends Notifier<SpotCategory?> {
  @override
  SpotCategory? build() => null;

  void select(SpotCategory? category) => state = category;
}

final mapSearchQueryProvider =
    NotifierProvider.autoDispose<MapSearchQuery, String>(MapSearchQuery.new);

class MapSearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;
}

final visibleSpotsProvider = Provider.autoDispose<AsyncValue<List<Spot>>>((
  ref,
) {
  final category = ref.watch(mapCategoryFilterProvider);
  final query = ref.watch(mapSearchQueryProvider);
  final filter = ref.watch(filterSpotsProvider);
  final nearby = ref.watch(nearbySpotsProvider);
  if (nearby case AsyncError(:final error, :final stackTrace)) {
    return AsyncError(error, stackTrace);
  }
  // Pendant le chargement d'une nouvelle zone, on garde les spots déjà affichés : ni clignotement ni indicateur.
  final spots = nearby.value;
  if (spots == null) return const AsyncLoading();
  return AsyncData(filter(spots, category: category, query: query));
});

final selectedSpotIdProvider =
    NotifierProvider.autoDispose<SelectedSpotId, String?>(SelectedSpotId.new);

class SelectedSpotId extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? spotId) => state = spotId;
}

final spotFocusProvider = NotifierProvider.autoDispose<SpotFocus, String?>(
  SpotFocus.new,
);

class SpotFocus extends Notifier<String?> {
  GeoPosition? _location;

  @override
  String? build() => null;

  void focus(Spot spot) {
    state = spot.id;
    _location = spot.location;
    ref.read(selectedSpotIdProvider.notifier).select(spot.id);
    ref.read(mapCameraProvider)?.moveTo(spot.location, framing: MapFraming.top);
  }

  void release() {
    final location = _location;
    state = null;
    _location = null;
    if (location != null) ref.read(mapCameraProvider)?.moveTo(location);
  }
}

final mapZoomProvider = NotifierProvider.autoDispose<MapZoom, double>(
  MapZoom.new,
);

// Zoom arrondi au demi-niveau : les groupes ne sont recalculés qu'à ces paliers.
class MapZoom extends Notifier<double> {
  @override
  double build() => initialMapZoom;

  void update(double zoom) {
    final rounded = (zoom * 2).round() / 2;
    if (rounded != state) state = rounded;
  }
}

final mapMarkersProvider = Provider.autoDispose<List<MapMarker>>((ref) {
  final spots = ref.watch(visibleSpotsProvider).value ?? const [];
  return ref.watch(clusterSpotsProvider)(
    spots,
    zoom: ref.watch(mapZoomProvider),
  );
});

enum MapFraming { visibleArea, top }

// Ce que les widgets peuvent demander à la carte, sans dépendre de MapLibre.
abstract interface class MapCamera {
  void moveTo(
    GeoPosition target, {
    double? zoom,
    MapFraming framing = MapFraming.visibleArea,
  });

  // Incline la carte et extrude les bâtiments (3D), ou la remet à plat vue du dessus (2D).
  void setTilted({required bool tilted});
}

final mapTiltedProvider = NotifierProvider.autoDispose<MapTilted, bool>(
  MapTilted.new,
);

class MapTilted extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() {
    state = !state;
    ref.read(mapCameraProvider)?.setTilted(tilted: state);
  }
}

final mapCameraProvider =
    NotifierProvider.autoDispose<MapCameraHolder, MapCamera?>(
      MapCameraHolder.new,
    );

class MapCameraHolder extends Notifier<MapCamera?> {
  @override
  MapCamera? build() => null;

  void attach(MapCamera camera) => state = camera;
}

// [bottomInset] : hauteur masquée par le panneau, pour centrer la carte au-dessus.
typedef SpotMapBuilder = Widget Function(
  BuildContext context,
  GeoPosition center,
  double bottomInset,
);

// Fabrique de la carte, surchargée en test (pas de moteur MapLibre sous flutter test).
final spotMapBuilderProvider = Provider<SpotMapBuilder>(
  (ref) =>
      (context, center, bottomInset) =>
          SpotMap(center: center, bottomInset: bottomInset),
);

// --- Liste des spots d'un même endroit --------------------------------------
// Ouverte en touchant un groupe que zoomer ne séparerait pas (ChooseClusterTap).
// Tri et recherche sont remis à zéro à la fermeture de la liste (autoDispose).

final placeSpotsSortProvider =
    NotifierProvider.autoDispose<PlaceSpotsSortController, PlaceSpotsSort>(
      PlaceSpotsSortController.new,
    );

class PlaceSpotsSortController extends Notifier<PlaceSpotsSort> {
  @override
  PlaceSpotsSort build() => PlaceSpotsSort.recent;

  void select(PlaceSpotsSort sort) => state = sort;
}

final placeSpotsQueryProvider =
    NotifierProvider.autoDispose<PlaceSpotsQuery, String>(PlaceSpotsQuery.new);

class PlaceSpotsQuery extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;
}

// Les spots du groupe touché, triés et filtrés par la recherche.
// Relus dans visibleSpotsProvider : un compteur qui change (favori, avis) est à jour
// dans la liste, et un spot supprimé en disparaît.
final placeSpotsProvider = Provider.autoDispose
    .family<List<Spot>, ClusterMarker>((ref, cluster) {
      final ids = {for (final spot in cluster.spots) spot.id};
      final visible = ref.watch(visibleSpotsProvider).value ?? cluster.spots;
      final spots = [
        for (final spot in visible)
          if (ids.contains(spot.id)) spot,
      ];
      final query = ref.watch(placeSpotsQueryProvider);
      final filtered = ref.watch(filterSpotsProvider)(spots, query: query);
      return ref.watch(sortSpotsProvider)(
        filtered,
        ref.watch(placeSpotsSortProvider),
      );
    });
