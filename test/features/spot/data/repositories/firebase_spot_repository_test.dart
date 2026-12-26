import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/local_first_stream.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/geo/geohash.dart';
import 'package:spotshare/features/spot/data/datasources/spot_local_data_source.dart';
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
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    repository = FirebaseSpotRepository(
      remote,
      SpotLocalDataSource(database),
      grace: Duration.zero,
    );
  });

  test('convertit le DTO en entité', () async {
    when(() => remote.watchSpot('s1'))
        .thenAnswer((_) => Stream.value((data: _dto, isFromCache: false)));

    final spot = await repository.watchSpot('s1').first;

    expect(spot.id, 's1');
    expect(spot.category, SpotCategory.cafe);
  });

  test('lève NotFoundFailure quand le serveur ne trouve pas le spot', () {
    when(() => remote.watchSpot('s1'))
        .thenAnswer((_) => Stream.value((data: null, isFromCache: false)));

    expect(repository.watchSpot('s1'), emitsError(isA<NotFoundFailure>()));
  });

  test('traite un spot mal formé comme introuvable', () {
    when(
      () => remote.watchSpot('bad'),
    ).thenAnswer((_) => Stream.value((data: _malformed, isFromCache: false)));

    expect(repository.watchSpot('bad'), emitsError(isA<NotFoundFailure>()));
  });

  test('lève NetworkFailure quand le spot est absent du cache', () {
    when(() => remote.watchSpot('s1'))
        .thenAnswer((_) => Stream.value((data: null, isFromCache: true)));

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
        .thenAnswer((_) => Stream.value((data: [_dto], isFromCache: false)));

    final spots = await repository.watchRecentSpots(limit: 5).first;

    expect(spots.single.id, 's1');
  });

  test('écarte un spot mal formé des spots récents', () async {
    when(() => remote.watchRecentSpots(5)).thenAnswer(
      (_) => Stream.value((data: [_malformed, _dto], isFromCache: false)),
    );

    final spots = await repository.watchRecentSpots(limit: 5).first;

    expect(spots.map((s) => s.id), ['s1']);
  });

  group('copie locale', () {
    late StreamController<RemoteAnswer<List<SpotDto>>> recent;

    SpotDto dto(String id, int day) => SpotDto(
      id: id,
      title: id,
      description: 'desc',
      category: 'cafe',
      address: 'adresse',
      location: const GeoPoint(48.85, 2.35),
      media: const [
        SpotMediaDto(type: 'photo', url: 'p.jpg'),
        SpotMediaDto(
          type: 'video',
          url: 'v.mp4',
          thumbnailUrl: 'v.jpg',
          durationMs: 1500,
        ),
      ],
      tags: const ['calme'],
      authorId: 'author',
      createdAt: DateTime(2026, 11, day),
      averageRating: 4.5,
      ratingCount: 2,
      favoriteCount: 3,
      ratingDistribution: const {4: 1, 5: 1},
    );

    setUp(() {
      recent = StreamController.broadcast();
      addTearDown(recent.close);
      when(() => remote.watchRecentSpots(any()))
          .thenAnswer((_) => recent.stream);
    });

    // Ce que l'écran a reçu, une fois la base et les flux au repos.
    Future<List<List<String>>> seenAfter(
      List<RemoteAnswer<List<SpotDto>>> answers, {
      int limit = 3,
    }) async {
      final seen = <List<String>>[];
      final subscription = repository
          .watchRecentSpots(limit: limit)
          .listen((spots) => seen.add([for (final s in spots) s.id]));
      await pumpEventQueue();
      for (final answer in answers) {
        recent.add(answer);
        await pumpEventQueue();
      }
      await subscription.cancel();
      return seen;
    }

    test('un spot relu sans réseau est identique', () async {
      when(() => remote.watchSpot('a')).thenAnswer(
        (_) => Stream.value((data: dto('a', 1), isFromCache: false)),
      );
      final online = await repository.watchSpot('a').first;

      when(() => remote.watchSpot('a')).thenAnswer((_) => const Stream.empty());
      final offline = await repository.watchSpot('a').first;

      expect(offline, online);
      expect(offline.media, hasLength(2));
      expect(offline.ratingDistribution.fiveStars, 1);
    });

    test('les spots connus s\'affichent avant la réponse du serveur', () async {
      await seenAfter([
        (data: [dto('b', 2), dto('a', 1)], isFromCache: false),
      ]);

      expect(await seenAfter([]), [
        ['b', 'a'],
      ]);
    });

    test('les spots gardés se lisent sans interroger le serveur', () async {
      await seenAfter([
        (data: [dto('b', 2), dto('a', 1)], isFromCache: false),
      ]);
      clearInteractions(remote);

      final saved = await repository.watchSavedSpots(limit: 10).first;

      expect(saved.map((s) => s.id), ['b', 'a']);
      verifyZeroInteractions(remote);
    });

    test('un spot supprimé sur le serveur disparaît', () async {
      final seen = await seenAfter([
        (data: [dto('b', 2), dto('a', 1)], isFromCache: false),
        (data: [dto('a', 1)], isFromCache: false),
      ]);

      expect(seen, [
        ['b', 'a'],
        ['a'],
      ]);
    });

    test('une réponse du cache ne supprime rien', () async {
      final seen = await seenAfter([
        (data: [dto('b', 2), dto('a', 1)], isFromCache: false),
        (data: [dto('a', 1)], isFromCache: true),
      ]);

      expect(seen.last, ['b', 'a']);
    });

    test('un spot sorti de la page par la limite est gardé', () async {
      await seenAfter([
        (data: [dto('b', 2), dto('a', 1)], isFromCache: false),
      ], limit: 2);
      await seenAfter([
        (data: [dto('c', 3), dto('b', 2)], isFromCache: false),
      ], limit: 2);

      expect(await seenAfter([]), [
        ['c', 'b', 'a'],
      ]);
    });

    test('jamais chargé et hors ligne : NetworkFailure, pas « vide »', () {
      when(() => remote.watchRecentSpots(5))
          .thenAnswer((_) => Stream.value((data: const [], isFromCache: true)));

      expect(
        repository.watchRecentSpots(limit: 5),
        emitsError(isA<NetworkFailure>()),
      );
    });

    test('vide confirmé par le serveur : liste vide', () async {
      expect(await seenAfter([(data: const [], isFromCache: false)]), [
        <String>[],
      ]);
    });

    test('une erreur du serveur ne remplace pas les spots affichés', () async {
      await seenAfter([
        (data: [dto('a', 1)], isFromCache: false),
      ]);
      when(() => remote.watchRecentSpots(5)).thenAnswer(
        (_) => Stream.error(FirebaseException(plugin: 'f', code: 'internal')),
      );
      final events = <Object>[];
      final subscription = repository
          .watchRecentSpots(limit: 5)
          .listen((s) => events.add(s.length), onError: events.add);
      await pumpEventQueue();
      await subscription.cancel();

      expect(events.last, 1);
    });
  });

  group('watchNearbySpots', () {
    const paris = GeoPosition(latitude: 48.8566, longitude: 2.3522);

    Map<String, RemoteAnswer<List<SpotDto>>> cell(
      List<SpotDto> dtos, {
      bool isFromCache = false,
    }) => {'u09t': (data: dtos, isFromCache: isFromCache)};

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
      geohash: geohashFor(latitude, longitude),
    );

    test('interroge les cellules autour du centre', () async {
      when(() => remote.watchSpotsByGeohash(any()))
          .thenAnswer((_) => Stream.value(cell([])));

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
          (_) => Stream.value(
            cell([
              dtoAt('loin', 48.8656, 2.3522),
              dtoAt('hors-rayon', 48.8786, 2.3522),
              dtoAt('proche', 48.8575, 2.3522),
            ]),
          ),
        );

        final spots = await repository.watchNearbySpots(paris).first;

        expect(spots.map((s) => s.id), ['proche', 'loin']);
      },
    );

    test('écarte un spot mal formé sans casser le flux', () async {
      when(() => remote.watchSpotsByGeohash(any())).thenAnswer(
        (_) =>
            Stream.value(cell([_malformed, dtoAt('proche', 48.8575, 2.3522)])),
      );

      final spots = await repository.watchNearbySpots(paris).first;

      expect(spots.map((s) => s.id), ['proche']);
    });

    test('un spot absent d\'une cellule confirmée disparaît', () async {
      final a = dtoAt('a', 48.8575, 2.3522);
      final b = dtoAt('b', 48.8576, 2.3522);
      when(() => remote.watchSpotsByGeohash(any())).thenAnswer(
        (_) => Stream.fromIterable([
          cell([a, b]),
          cell([b], isFromCache: true),
          cell([b]),
        ]),
      );
      final seen = <int>[];
      final subscription = repository
          .watchNearbySpots(paris)
          .listen((spots) => seen.add(spots.length));
      await pumpEventQueue();
      await subscription.cancel();

      expect(seen, [2, 1]);
    });

    test('zone jamais chargée hors ligne : NetworkFailure', () {
      when(() => remote.watchSpotsByGeohash(any()))
          .thenAnswer((_) => Stream.value(cell([], isFromCache: true)));

      expect(
        repository.watchNearbySpots(paris),
        emitsError(isA<NetworkFailure>()),
      );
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
