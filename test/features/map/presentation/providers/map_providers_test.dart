import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/map/domain/entities/map_marker.dart';
import 'package:spotshare/features/map/domain/entities/place_spots_sort.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

import '../../../../helpers/fake_location_repository.dart';
import '../../../../helpers/fake_spot_map.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  const lyon = GeoPosition(latitude: 45.7640, longitude: 4.8357);
  final cafe = buildSpot(id: 'a');
  final park = buildSpot(
    id: 'b',
    title: 'Jardin des Plantes',
    category: SpotCategory.park,
    location: lyon,
  );

  late FakeLocationRepository location;
  late FakeSpotRepository spots;

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        locationRepositoryProvider.overrideWithValue(location),
        spotRepositoryProvider.overrideWithValue(spots),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    location = FakeLocationRepository();
    spots = FakeSpotRepository(nearby: [cafe, park]);
    addTearDown(spots.dispose);
  });

  test('le centre de la carte est la position de l’utilisateur', () async {
    final container = createContainer();
    container.listen(mapCenterProvider, (_, _) {});

    expect(
      await container.read(mapCenterProvider.future),
      FakeLocationRepository.paris,
    );
  });

  test('sans position, la carte se replie sur le centre par défaut', () async {
    location.failure = const LocationDeniedFailure();
    final container = createContainer();
    container.listen(mapCenterProvider, (_, _) {});
    container.listen(userPositionProvider, (_, _) {});

    expect(await container.read(mapCenterProvider.future), defaultMapCenter);
    expect(
      container.read(userPositionProvider).error,
      isA<LocationDeniedFailure>(),
    );
  });

  test(
    'les spots proches sont cherchés autour du centre : loading puis data',
    () async {
      final container = createContainer();
      final states = <AsyncValue<Object?>>[];
      container.listen(
        nearbySpotsProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );

      await container.read(nearbySpotsProvider.future);

      expect(states.first.isLoading, isTrue);
      expect(states.last.value, [cafe, park]);
      expect(spots.requestedNearbyCenters, [FakeLocationRepository.paris]);
    },
  );

  test('une erreur du repository arrive en AsyncError', () async {
    spots.failure = const NetworkFailure();
    final container = createContainer();
    container.listen(nearbySpotsProvider, (_, _) {});

    await expectLater(
      container.read(nearbySpotsProvider.future),
      throwsA(isA<NetworkFailure>()),
    );
    expect(container.read(visibleSpotsProvider).error, isA<NetworkFailure>());
  });

  test('la recherche suit la carte quand elle est déplacée loin', () async {
    final container = createContainer();
    container.listen(nearbySpotsProvider, (_, _) {});
    await container.read(nearbySpotsProvider.future);

    container.read(movedSearchAreaProvider.notifier).follow(lyon, zoom: 16);
    await container.read(nearbySpotsProvider.future);

    expect(spots.requestedNearbyCenters, [FakeLocationRepository.paris, lyon]);
    expect(spots.requestedNearbyRadii.last, 2000);
  });

  test(
    'changer de zone garde les spots affichés, sans repasser en chargement',
    () async {
      final container = createContainer();
      final states = <AsyncValue<Object?>>[];
      container.listen(visibleSpotsProvider, (_, next) => states.add(next));
      await container.read(nearbySpotsProvider.future);
      states.clear();

      container.read(movedSearchAreaProvider.notifier).follow(lyon, zoom: 16);
      expect(container.read(visibleSpotsProvider).value, [cafe, park]);
      await container.read(nearbySpotsProvider.future);
      await container.pump();

      expect(spots.requestedNearbyCenters.last, lyon);
      expect(states.every((s) => s is AsyncData), isTrue);
    },
  );

  test('un petit déplacement ne relance pas la recherche', () async {
    final container = createContainer();
    container.listen(nearbySpotsProvider, (_, _) {});
    await container.read(nearbySpotsProvider.future);

    container
        .read(movedSearchAreaProvider.notifier)
        .follow(
          const GeoPosition(latitude: 48.8611, longitude: 2.3522),
          zoom: 16,
        );
    await container.pump();

    expect(container.read(movedSearchAreaProvider), isNull);
    expect(spots.requestedNearbyCenters, hasLength(1));
  });

  test('dézoomer élargit le rayon demandé', () async {
    final container = createContainer();
    container.listen(nearbySpotsProvider, (_, _) {});
    await container.read(nearbySpotsProvider.future);

    container
        .read(movedSearchAreaProvider.notifier)
        .follow(FakeLocationRepository.paris, zoom: 8);
    await container.read(nearbySpotsProvider.future);

    expect(spots.requestedNearbyRadii.last, greaterThan(100000));
  });

  test('reset revient à la recherche autour de la position', () async {
    final container = createContainer();
    container.listen(nearbySpotsProvider, (_, _) {});
    await container.read(nearbySpotsProvider.future);
    container.read(movedSearchAreaProvider.notifier).follow(lyon, zoom: 16);
    await container.read(nearbySpotsProvider.future);

    container.read(movedSearchAreaProvider.notifier).reset();
    await container.read(nearbySpotsProvider.future);

    expect(spots.requestedNearbyCenters.last, FakeLocationRepository.paris);
  });

  test('catégorie et recherche filtrent les spots visibles', () async {
    final container = createContainer();
    container.listen(visibleSpotsProvider, (_, _) {});
    await container.read(nearbySpotsProvider.future);

    container
        .read(mapCategoryFilterProvider.notifier)
        .select(SpotCategory.park);
    expect(container.read(visibleSpotsProvider).value, [park]);

    container.read(mapSearchQueryProvider.notifier).update('café');
    expect(container.read(visibleSpotsProvider).value, isEmpty);

    container.read(mapCategoryFilterProvider.notifier).select(null);
    expect(container.read(visibleSpotsProvider).value, [cafe]);
  });

  test('les marqueurs se regroupent quand on dézoome', () async {
    final container = createContainer();
    container.listen(mapMarkersProvider, (_, _) {});
    await container.read(nearbySpotsProvider.future);

    expect(container.read(mapMarkersProvider), [
      SpotMarker(cafe),
      SpotMarker(park),
    ]);

    container.read(mapZoomProvider.notifier).update(0);
    expect(container.read(mapMarkersProvider).single, isA<ClusterMarker>());
  });

  test('la bascule 2D / 3D change l’état et prévient la caméra', () {
    final container = createContainer();
    container.listen(mapTiltedProvider, (_, _) {});
    container.listen(mapCameraProvider, (_, _) {});
    final camera = FakeMapCamera();
    container.read(mapCameraProvider.notifier).attach(camera);

    expect(container.read(mapTiltedProvider), isTrue);

    container.read(mapTiltedProvider.notifier).toggle();
    expect(container.read(mapTiltedProvider), isFalse);

    container.read(mapTiltedProvider.notifier).toggle();
    expect(camera.tilts, [false, true]);
  });

  test(
    'la fiche ouverte sélectionne le spot et le place dans le haut de la carte',
    () {
      final container = createContainer();
      container.listen(spotFocusProvider, (_, _) {});
      container.listen(selectedSpotIdProvider, (_, _) {});
      container.listen(mapCameraProvider, (_, _) {});
      final camera = FakeMapCamera();
      container.read(mapCameraProvider.notifier).attach(camera);

      container.read(spotFocusProvider.notifier).focus(park);

      expect(container.read(spotFocusProvider), 'b');
      expect(container.read(selectedSpotIdProvider), 'b');
      expect(camera.moves.single, (
        target: lyon,
        zoom: null,
        framing: MapFraming.top,
      ));

      container.read(spotFocusProvider.notifier).release();

      expect(container.read(spotFocusProvider), isNull);
      expect(container.read(selectedSpotIdProvider), 'b');
      expect(camera.moves.last, (
        target: lyon,
        zoom: null,
        framing: MapFraming.visibleArea,
      ));
    },
  );

  test('le zoom est arrondi au demi-niveau', () {
    final container = createContainer();
    container.listen(mapZoomProvider, (_, _) {});

    container.read(mapZoomProvider.notifier).update(15.7);
    expect(container.read(mapZoomProvider), 15.5);

    container.read(mapZoomProvider.notifier).update(15.8);
    expect(container.read(mapZoomProvider), 16);
  });

  test(
    'la liste d’un même endroit : ses spots seulement, triés et filtrés',
    () async {
      final older = buildSpot(
        id: 'c',
        title: 'Bar voisin',
        createdAt: DateTime(2026),
        favoriteCount: 7,
      );
      spots = FakeSpotRepository(nearby: [cafe, park, older]);
      addTearDown(spots.dispose);
      final container = createContainer();
      final place = ClusterMarker(
        spots: [cafe, older],
        position: cafe.location,
      );
      container.listen(placeSpotsProvider(place), (_, _) {});
      await container.read(nearbySpotsProvider.future);

      // Plus récents par défaut ; le parc, hors du groupe, n'y est pas.
      expect(container.read(placeSpotsProvider(place)), [cafe, older]);

      container
          .read(placeSpotsSortProvider.notifier)
          .select(PlaceSpotsSort.mostLiked);
      expect(container.read(placeSpotsProvider(place)), [older, cafe]);

      container.read(placeSpotsQueryProvider.notifier).update('bar');
      expect(container.read(placeSpotsProvider(place)), [older]);
    },
  );
}
