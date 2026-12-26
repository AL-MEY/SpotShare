import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/offline_writer.dart';
import 'package:spotshare/features/spot/data/datasources/favorite_local_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/favorite_remote_data_source.dart';
import 'package:spotshare/features/spot/data/models/favorite_dto.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_favorite_repository.dart';

class _MockRemote extends Mock implements FavoriteRemoteDataSource {}

void main() {
  final online = OfflineWriter(() => true);
  final offline = OfflineWriter(() => false);
  late FakeFirebaseFirestore firestore;
  late FirebaseFavoriteRepository repository;
  late FavoriteLocalDataSource local;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    local = FavoriteLocalDataSource(database);
    repository = FirebaseFavoriteRepository(
      FavoriteRemoteDataSource(firestore),
      local,
      online,
    );
  });

  test('ajoute puis retire un favori, le flux suit', () async {
    expect(
      await repository.watchIsFavorite(spotId: 's1', userId: 'u1').first,
      isFalse,
    );

    await repository.setFavorite(spotId: 's1', userId: 'u1', favorite: true);

    final doc = await firestore.doc('spots/s1/favorites/u1').get();
    expect(doc.data()!.keys, unorderedEquals(['createdAt', 'uid']));
    expect(doc.data()!['uid'], 'u1');
    expect(
      await repository.watchIsFavorite(spotId: 's1', userId: 'u1').first,
      isTrue,
    );

    await repository.setFavorite(spotId: 's1', userId: 'u1', favorite: false);

    expect(
      (await firestore.doc('spots/s1/favorites/u1').get()).exists,
      isFalse,
    );
  });

  test(
    'liste mes favoris, tous spots confondus, du plus récent au plus ancien',
    () async {
      Future<void> addFavorite(String spotId, String uid, int day) =>
          firestore.doc('spots/$spotId/favorites/$uid').set({
            'createdAt': Timestamp.fromDate(DateTime(2026, 1, day)),
            'uid': uid,
          });
      await addFavorite('old', 'u1', 1);
      await addFavorite('new', 'u1', 5);
      await addFavorite('other', 'u2', 3);

      expect(await repository.watchFavoriteSpotIds('u1').first, ['new', 'old']);
    },
  );

  test('un favori retiré depuis un autre appareil disparaît', () async {
    await repository.setFavorite(spotId: 's1', userId: 'u1', favorite: true);
    await firestore.doc('spots/s1/favorites/u1').delete();

    expect(repository.watchFavoriteSpotIds('u1'), emitsThrough(isEmpty));
  });

  test('un favori refusé par le serveur est annulé sur l\'appareil', () async {
    final remote = _MockRemote();
    final repo = FirebaseFavoriteRepository(remote, local, online);
    when(() => remote.addFavorite('s1', 'u1'))
        .thenThrow(FirebaseException(plugin: 'f', code: 'permission-denied'));

    await expectLater(
      repo.setFavorite(spotId: 's1', userId: 'u1', favorite: true),
      throwsA(isA<PermissionFailure>()),
    );

    expect(await local.favorite('s1', 'u1').get(), isEmpty);
  });

  test('hors ligne, le favori est gardé sans attendre le serveur', () async {
    final remote = _MockRemote();
    final server = Completer<void>();
    final repo = FirebaseFavoriteRepository(remote, local, offline);
    when(() => remote.addFavorite('s1', 'u1')).thenAnswer((_) => server.future);

    await repo.setFavorite(spotId: 's1', userId: 'u1', favorite: true);
    expect(await local.favorite('s1', 'u1').get(), hasLength(1));

    // Au retour du réseau, le serveur refuse : le spot a été supprimé entre-temps.
    server.completeError(
      FirebaseException(plugin: 'f', code: 'permission-denied'),
    );
    await pumpEventQueue();
    expect(await local.favorite('s1', 'u1').get(), isEmpty);
  });

  test('des favoris en attente gardent leur ordre et leur date', () async {
    final remote = _MockRemote();
    final repo = FirebaseFavoriteRepository(remote, local, offline);
    when(() => remote.addFavorite(any(), 'u1'))
        .thenAnswer((_) => Completer<void>().future);
    await repo.setFavorite(spotId: 'old', userId: 'u1', favorite: true);
    await repo.setFavorite(spotId: 'new', userId: 'u1', favorite: true);
    final before = await local.favoritesOf('u1', 10).get();
    // Sans réponse du serveur, Firestore ne connaît pas encore les dates.
    when(() => remote.watchFavorites('u1', 50)).thenAnswer(
      (_) => Stream.value((
        data: const [
          FavoriteDto(spotId: 'new', createdAt: null),
          FavoriteDto(spotId: 'old', createdAt: null),
        ],
        isFromCache: false,
      )),
    );

    final subscription = repo.watchFavoriteSpotIds('u1').listen((_) {});
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    expect(await local.favoritesOf('u1', 10).get(), before);
    expect(before.map((f) => f.spotId), ['new', 'old']);
  });

  test('convertit les erreurs en Failure', () async {
    final remote = _MockRemote();
    final repo = FirebaseFavoriteRepository(remote, local, online);
    when(() => remote.watchFavorite('s1', 'u1')).thenAnswer(
      (_) => Stream.error(FirebaseException(plugin: 'f', code: 'unavailable')),
    );
    when(() => remote.addFavorite('s1', 'u1'))
        .thenThrow(FirebaseException(plugin: 'f', code: 'permission-denied'));

    expect(
      repo.watchIsFavorite(spotId: 's1', userId: 'u1'),
      emitsError(isA<NetworkFailure>()),
    );
    await expectLater(
      repo.setFavorite(spotId: 's1', userId: 'u1', favorite: true),
      throwsA(isA<PermissionFailure>()),
    );
  });
}
