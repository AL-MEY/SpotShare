import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

import '../../../../helpers/fake_favorite_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  late FakeSpotRepository spots;

  setUp(() {
    spots = FakeSpotRepository(spot: buildSpot());
  });

  tearDown(() async {
    await spots.dispose();
  });

  ProviderContainer makeContainer({String? userId = 'u1'}) {
    final container = ProviderContainer(
      overrides: [
        spotRepositoryProvider.overrideWithValue(spots),
        currentUserIdProvider.overrideWithValue(userId),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('spotProvider passe de loading à data', () async {
    final container = makeContainer();
    container.listen(spotProvider(spotId), (_, _) {});

    expect(container.read(spotProvider(spotId)), isA<AsyncLoading<Object?>>());
    final spot = await container.read(spotProvider(spotId).future);

    expect(spot.id, spotId);
  });

  test('spotProvider passe en erreur avec la Failure du repository', () async {
    spots.failure = const NetworkFailure();
    final container = makeContainer();
    container.listen(spotProvider(spotId), (_, _) {});

    await expectLater(
      container.read(spotProvider(spotId).future),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('favoriteCountProvider compte mon favori une seule fois', () async {
    final favorites = FakeFavoriteRepository();
    addTearDown(favorites.dispose);
    final container = ProviderContainer(
      overrides: [
        favoriteRepositoryProvider.overrideWithValue(favorites),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );
    addTearDown(container.dispose);
    int count(int serverCount) => container
        .listen(
          favoriteCountProvider((spotId: spotId, serverCount: serverCount)),
          (_, _) {},
        )
        .read();
    expect(count(5), 5);
    await pumpEventQueue();

    await favorites.setFavorite(spotId: spotId, userId: 'u1', favorite: true);
    await pumpEventQueue();
    expect(count(5), 6);
    expect(count(6), 6);

    await favorites.setFavorite(spotId: spotId, userId: 'u1', favorite: false);
    await pumpEventQueue();
    expect(count(6), 5);
  });

  group('spotContentProvider', () {
    test('ne notifie pas quand seuls note et compteurs changent', () async {
      final container = makeContainer();
      var notified = 0;
      container.listen(spotContentProvider(spotId), (_, _) => notified++);
      await container.read(spotProvider(spotId).future);
      await pumpEventQueue();
      notified = 0;

      spots.emit(buildSpot(averageRating: 4, ratingCount: 3, favoriteCount: 6));
      await pumpEventQueue();

      expect(notified, 0);
    });

    test('notifie quand le contenu change', () async {
      final container = makeContainer();
      var notified = 0;
      container.listen(spotContentProvider(spotId), (_, _) => notified++);
      await container.read(spotProvider(spotId).future);
      await pumpEventQueue();
      notified = 0;

      spots.emit(buildSpot(title: 'Nouveau titre'));
      await pumpEventQueue();

      expect(notified, 1);
      expect(
        container.read(spotContentProvider(spotId)).value?.title,
        'Nouveau titre',
      );
    });
  });
}
