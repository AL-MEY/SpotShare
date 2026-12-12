import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/data/datasources/favorite_remote_data_source.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_favorite_repository.dart';

class _MockRemote extends Mock implements FavoriteRemoteDataSource {}

void main() {
  late FakeFirebaseFirestore firestore;
  late FirebaseFavoriteRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirebaseFavoriteRepository(
      FavoriteRemoteDataSource(firestore),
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

  test('convertit les erreurs en Failure', () async {
    final remote = _MockRemote();
    final repo = FirebaseFavoriteRepository(remote);
    when(() => remote.watchIsFavorite('s1', 'u1')).thenAnswer(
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
