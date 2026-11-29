import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/models/spot_dto.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_spot_repository.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

class _MockRemote extends Mock implements SpotRemoteDataSource {}

final _epoch = DateTime(2026);

final _malformed = SpotDto(
  id: 'bad',
  title: null,
  description: null,
  category: null,
  address: null,
  location: null,
  media: [],
  tags: [],
  authorId: null,
  createdAt: _epoch,
  averageRating: 0,
  ratingCount: 0,
  favoriteCount: 0,
);

final _dto = SpotDto(
  id: 's1',
  title: 'Café du coin',
  description: 'desc',
  category: 'cafe',
  address: 'adresse',
  location: const GeoPoint(48.85, 2.35),
  media: const [],
  tags: const [],
  authorId: 'author',
  createdAt: DateTime(2026, 11),
  averageRating: 0,
  ratingCount: 0,
  favoriteCount: 0,
);

void main() {
  late _MockRemote remote;
  late FirebaseSpotRepository repository;

  setUp(() {
    remote = _MockRemote();
    repository = FirebaseSpotRepository(remote);
  });

  test('convertit le DTO en entité', () async {
    when(() => remote.watchSpot('s1'))
        .thenAnswer((_) => Stream.value((dto: _dto, isFromCache: false)));

    final spot = await repository.watchSpot('s1').first;

    expect(spot.id, 's1');
    expect(spot.category, SpotCategory.cafe);
  });

  test('lève NotFoundFailure quand le serveur ne trouve pas le spot', () {
    when(() => remote.watchSpot('s1'))
        .thenAnswer((_) => Stream.value((dto: null, isFromCache: false)));

    expect(repository.watchSpot('s1'), emitsError(isA<NotFoundFailure>()));
  });

  test('traite un spot mal formé comme introuvable', () {
    when(() => remote.watchSpot('bad'))
        .thenAnswer((_) => Stream.value((dto: _malformed, isFromCache: false)));

    expect(repository.watchSpot('bad'), emitsError(isA<NotFoundFailure>()));
  });

  test('lève NetworkFailure quand le spot est absent du cache', () {
    when(() => remote.watchSpot('s1'))
        .thenAnswer((_) => Stream.value((dto: null, isFromCache: true)));

    expect(repository.watchSpot('s1'), emitsError(isA<NetworkFailure>()));
  });

  test(
    'convertit une FirebaseException permission-denied en PermissionFailure',
    () {
      when(() => remote.watchSpot('s1')).thenAnswer(
        (_) => Stream.error(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          ),
        ),
      );

      expect(repository.watchSpot('s1'), emitsError(isA<PermissionFailure>()));
    },
  );

  test('convertit les spots récents en entités', () async {
    when(() => remote.watchRecentSpots(5))
        .thenAnswer((_) => Stream.value([_dto]));

    final spots = await repository.watchRecentSpots(limit: 5).first;

    expect(spots.single.id, 's1');
  });

  test('écarte un spot mal formé des spots récents', () async {
    when(() => remote.watchRecentSpots(5))
        .thenAnswer((_) => Stream.value([_malformed, _dto]));

    final spots = await repository.watchRecentSpots(limit: 5).first;

    expect(spots.map((s) => s.id), ['s1']);
  });

  group('watchNearbySpots', () {
    const paris = GeoPosition(latitude: 48.8566, longitude: 2.3522);

    SpotDto dtoAt(String id, double latitude, double longitude) => SpotDto(
      id: id,
      title: id,
      description: 'desc',
      category: 'cafe',
      address: 'adresse',
      location: GeoPoint(latitude, longitude),
      media: const [],
      tags: const [],
      authorId: 'author',
      createdAt: DateTime(2026, 11),
      averageRating: 0,
      ratingCount: 0,
      favoriteCount: 0,
    );

    test('interroge les cellules autour du centre', () async {
      when(() => remote.watchSpotsByGeohash(any()))
          .thenAnswer((_) => Stream.value(const []));

      await repository.watchNearbySpots(paris).first;

      final prefixes =
          verify(() => remote.watchSpotsByGeohash(captureAny())).captured.single
              as Set<String>;
      expect(prefixes, contains('u09tv'));
    });

    test(
      'écarte les spots hors du rayon et trie du plus proche au plus loin',
      () async {
        when(() => remote.watchSpotsByGeohash(any())).thenAnswer(
          (_) => Stream.value([
            dtoAt('loin', 48.8656, 2.3522),
            dtoAt('hors-rayon', 48.9566, 2.3522),
            dtoAt('proche', 48.8575, 2.3522),
          ]),
        );

        final spots = await repository.watchNearbySpots(paris).first;

        expect(spots.map((s) => s.id), ['proche', 'loin']);
      },
    );

    test('écarte un spot mal formé sans casser le flux', () async {
      when(() => remote.watchSpotsByGeohash(any())).thenAnswer(
        (_) => Stream.value([_malformed, dtoAt('proche', 48.8575, 2.3522)]),
      );

      final spots = await repository.watchNearbySpots(paris).first;

      expect(spots.map((s) => s.id), ['proche']);
    });

    test('convertit une erreur Firestore en Failure', () {
      when(() => remote.watchSpotsByGeohash(any())).thenAnswer(
        (_) => Stream.error(
          FirebaseException(plugin: 'firestore', code: 'unavailable'),
        ),
      );

      expect(
        repository.watchNearbySpots(paris).first,
        throwsA(isA<NetworkFailure>()),
      );
    });
  });
}
