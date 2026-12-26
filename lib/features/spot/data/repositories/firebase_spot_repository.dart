import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/local_first_stream.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/core/geo/geo_distance.dart';
import 'package:spotshare/core/geo/geohash.dart';
import 'package:spotshare/features/spot/data/datasources/spot_local_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/mappers/spot_row_mapper.dart';
import 'package:spotshare/features/spot/data/models/spot_dto.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';

// Chaque lecture suit la même règle (LocalFirstStream) : l'écran lit Drift, Firestore met Drift à jour.
class FirebaseSpotRepository implements SpotRepository {
  const FirebaseSpotRepository(
    this._remote,
    this._local, {
    this._grace = LocalFirstStream.defaultGrace,
  });

  final SpotRemoteDataSource _remote;
  final SpotLocalDataSource _local;
  final Duration _grace;

  @override
  Stream<Spot> watchSpot(String spotId) => LocalFirstStream(
    query: _local.spot(spotId),
    toValue: (rows) => rows.firstOrNull?.toEntity(),
    remote: _remote.watchSpot(spotId),
    save: (answer) async {
      final row = answer.data?.toRow();
      if (row != null) {
        await _local.saveSpot(row);
      } else if (!answer.isFromCache) {
        // Supprimé, ou mal formé : traité comme introuvable.
        await _local.deleteSpot(spotId);
      }
    },
    emptyMeaning: (answer) => switch (answer) {
      _ when answer.data?.toRow() != null => EmptyMeaning.keepWaiting,
      _ when answer.isFromCache => EmptyMeaning.notLoaded,
      _ => EmptyMeaning.reallyEmpty,
    },
    grace: _grace,
  ).stream.map((spot) => spot ?? (throw const NotFoundFailure()));

  @override
  Stream<List<Spot>> watchRecentSpots({int limit = 20}) =>
      _watchRecent(_remote.watchRecentSpots(limit), limit: limit);

  @override
  Stream<List<Spot>> watchSavedSpots({required int limit}) => _local
      .recentSpots(limit)
      .watch()
      .map(_toSpots)
      .handleError((Object e) => throw failureFrom(e));

  @override
  Stream<List<Spot>> watchSpotsByAuthor(String authorId, {int limit = 50}) =>
      _watchRecent(
        _remote.watchSpotsByAuthor(authorId, limit),
        limit: limit,
        authorId: authorId,
      );

  Stream<List<Spot>> _watchRecent(
    Stream<RemoteAnswer<List<SpotDto>>> remote, {
    required int limit,
    String? authorId,
  }) => LocalFirstStream(
    query: _local.recentSpots(limit, authorId: authorId),
    toValue: _toSpots,
    remote: remote,
    save: (answer) => _local.saveRecentSpots(
      _toRows(answer.data),
      isConfirmed: !answer.isFromCache,
      isLastPage: answer.data.length < limit,
      authorId: authorId,
    ),
    emptyMeaning: (answer) =>
        answer.isFromCache ? EmptyMeaning.notLoaded : EmptyMeaning.reallyEmpty,
    grace: _grace,
  ).stream;

  @override
  Stream<List<Spot>> watchNearbySpots(
    GeoPosition center, {
    double radiusInMeters = SpotRepository.defaultNearbyRadiusInMeters,
  }) {
    double distanceTo(Spot spot) => distanceInMeters(
      center.latitude,
      center.longitude,
      spot.location.latitude,
      spot.location.longitude,
    );
    final prefixes = geohashPrefixesAround(
      center.latitude,
      center.longitude,
      radiusInMeters,
    );
    var saved = const <String, RemoteAnswer<List<SpotDto>>>{};
    return LocalFirstStream(
      query: _local.spotsByGeohash(prefixes),
      // Les cellules débordent du disque : on refiltre sur la distance réelle.
      toValue: (rows) =>
          _toSpots(rows)
              .where((spot) => distanceTo(spot) <= radiusInMeters)
              .toList()
            ..sort((a, b) => distanceTo(a).compareTo(distanceTo(b))),
      remote: _remote.watchSpotsByGeohash(prefixes),
      save: (cells) async {
        for (final MapEntry(key: prefix, value: cell) in cells.entries) {
          // Une cellule change, les autres restent les mêmes : rien à réécrire pour elles.
          if (saved[prefix] == cell) continue;
          await _local.saveCell(
            prefix,
            _toRows(cell.data),
            isComplete:
                !cell.isFromCache &&
                cell.data.length < SpotRemoteDataSource.maxSpotsPerCell,
          );
        }
        saved = cells;
      },
      emptyMeaning: (cells) => cells.values.any((cell) => cell.isFromCache)
          ? EmptyMeaning.notLoaded
          : EmptyMeaning.reallyEmpty,
      grace: _grace,
    ).stream;
  }
}

// Un spot mal formé est écarté sans casser la liste.
List<SpotRow> _toRows(List<SpotDto> dtos) => [
  for (final dto in dtos) ?dto.toRow(),
];

List<Spot> _toSpots(List<SpotRow> rows) => [
  for (final row in rows) row.toEntity(),
];
