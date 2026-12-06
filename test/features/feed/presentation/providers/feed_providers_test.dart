import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/feed/domain/entities/feed_tab.dart';
import 'package:spotshare/features/feed/domain/entities/feed_zone.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_favorite_repository.dart';
import '../../../../helpers/fake_location_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  final now = DateTime.now();
  final cafe = buildSpot(
    id: 'cafe',
    createdAt: now.subtract(const Duration(days: 2)),
  );
  final park = buildSpot(
    id: 'park',
    category: SpotCategory.park,
    createdAt: now.subtract(const Duration(hours: 1)),
  );
  const chosen = GeoPosition(latitude: 45.764, longitude: 4.8357);

  late FakeSpotRepository spots;
  late FakeLocationRepository location;
  late FakeFavoriteRepository favorites;
  late FakeAuthRepository auth;

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        spotRepositoryProvider.overrideWithValue(spots),
        locationRepositoryProvider.overrideWithValue(location),
        favoriteRepositoryProvider.overrideWithValue(favorites),
        authRepositoryProvider.overrideWithValue(auth),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  // Lit le flux affiché une fois chargé (l'écoute garde le provider en vie).
  // pumpEventQueue laisse aussi le faux flux s'abonner à ses émissions suivantes.
  Future<List<String>> feedIds(ProviderContainer container) async {
    final subscription = container.listen(feedSpotIdsProvider, (_, _) {});
    addTearDown(subscription.close);
    await pumpEventQueue();
    return container.read(feedSpotIdsProvider).requireValue.ids;
  }

  setUp(() {
    spots = FakeSpotRepository(recent: [cafe, park], nearby: [park, cafe]);
    location = FakeLocationRepository();
    favorites = FakeFavoriteRepository();
    auth = FakeAuthRepository(FakeAuthRepository.user);
    addTearDown(spots.dispose);
    addTearDown(favorites.dispose);
    addTearDown(auth.dispose);
  });

  group('Pour toi', () {
    test(
      'lit les spots récents et les classe (le plus frais devant)',
      () async {
        final container = createContainer();

        expect(await feedIds(container), ['park', 'cafe']);
        expect(spots.requestedRecentLimits, [forYouPoolSize]);
      },
    );

    test('le filtre de catégorie ne garde que cette catégorie', () async {
      final container = createContainer();
      container.read(feedCategoryProvider.notifier).select(SpotCategory.cafe);

      expect(await feedIds(container), ['cafe']);
    });

    test('un compteur qui change ne change pas la liste d’ids', () async {
      final container = createContainer();
      await feedIds(container);
      var notified = 0;
      container.listen(feedSpotIdsProvider, (_, _) => notified++);

      spots.emitRecent([cafe, park.copyWith(favoriteCount: 3)]);
      await pumpEventQueue();

      expect(notified, 0);
      expect(container.read(feedSpotProvider('park'))?.favoriteCount, 3);
    });
  });

  group('À proximité', () {
    test('cherche autour de ma position avec le rayon par défaut', () async {
      final container = createContainer();
      container.read(feedTabProvider.notifier).select(FeedTab.nearby);

      expect(await feedIds(container), ['park', 'cafe']);
      expect(spots.requestedNearbyCenters.single, location.position);
      expect(spots.requestedNearbyRadii.single, FeedZone.defaultRadiusInMeters);
    });

    test('cherche autour du point choisi, avec le rayon choisi', () async {
      final container = createContainer();
      container.read(feedTabProvider.notifier).select(FeedTab.nearby);
      container.read(feedZoneProvider.notifier)
        ..choosePlace(chosen)
        ..setRadius(10000);

      await feedIds(container);

      expect(spots.requestedNearbyCenters.last, chosen);
      expect(spots.requestedNearbyRadii.last, 10000);
      expect(location.requests, 0);
    });

    test('position refusée : le flux passe en erreur, sans relance', () async {
      location.failure = const LocationDeniedFailure();
      final container = createContainer();
      container.read(feedTabProvider.notifier).select(FeedTab.nearby);
      final subscription = container.listen(feedSpotIdsProvider, (_, _) {});
      addTearDown(subscription.close);

      await pumpEventQueue();

      expect(
        container.read(feedSpotIdsProvider).error,
        isA<LocationDeniedFailure>(),
      );
    });
  });

  test(
    'changer d’onglet, de filtre ou de zone revient à la première carte',
    () {
      final container = createContainer();
      final index = container.read(feedActiveIndexProvider.notifier);

      index.show(3);
      container.read(feedTabProvider.notifier).select(FeedTab.nearby);
      expect(container.read(feedActiveIndexProvider), 0);

      index.show(2);
      container.read(feedCategoryProvider.notifier).select(SpotCategory.park);
      expect(container.read(feedActiveIndexProvider), 0);

      container.read(feedActiveIndexProvider.notifier).show(1);
      container.read(feedZoneProvider.notifier).setRadius(500);
      expect(container.read(feedActiveIndexProvider), 0);
    },
  );

  test('le son est coupé par défaut et se rétablit', () {
    final container = createContainer();

    expect(container.read(feedMutedProvider), isTrue);
    container.read(feedMutedProvider.notifier).toggle();
    expect(container.read(feedMutedProvider), isFalse);
  });
}
