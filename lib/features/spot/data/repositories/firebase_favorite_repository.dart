import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/local_first_stream.dart';
import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/core/network/offline_writer.dart';
import 'package:spotshare/features/spot/data/datasources/favorite_local_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/favorite_remote_data_source.dart';
import 'package:spotshare/features/spot/data/mappers/favorite_mapper.dart';
import 'package:spotshare/features/spot/domain/repositories/favorite_repository.dart';

class FirebaseFavoriteRepository implements FavoriteRepository {
  const FirebaseFavoriteRepository(
    this._remote,
    this._local,
    this._write, {
    this._grace = LocalFirstStream.defaultGrace,
  });

  final FavoriteRemoteDataSource _remote;
  final FavoriteLocalDataSource _local;
  final OfflineWriter _write;
  final Duration _grace;

  @override
  Stream<bool> watchIsFavorite({
    required String spotId,
    required String userId,
  }) => LocalFirstStream(
    query: _local.favorite(spotId, userId),
    toValue: (rows) => rows.isNotEmpty,
    remote: _remote.watchFavorite(spotId, userId),
    save: (answer) async {
      final favorite = answer.data;
      if (favorite != null) {
        final row = favorite.toRow(userId);
        await (favorite.isPending ? _local.savePending(row) : _local.save(row));
      } else if (!answer.isFromCache) {
        await _local.delete(spotId, userId);
      }
    },
    // Même non confirmé, « pas en favori » s'affiche : un cœur vide n'est pas une erreur.
    emptyMeaning: (_) => EmptyMeaning.reallyEmpty,
  ).stream;

  @override
  Stream<List<String>> watchFavoriteSpotIds(String userId, {int limit = 50}) =>
      LocalFirstStream(
        query: _local.favoritesOf(userId, limit),
        toValue: (rows) => [for (final row in rows) row.spotId],
        remote: _remote.watchFavorites(userId, limit),
        save: (answer) => _local.saveFavoritesOf(
          userId,
          [
            for (final f in answer.data)
              if (!f.isPending) f.toRow(userId),
          ],
          pending: [
            for (final f in answer.data)
              if (f.isPending) f.toRow(userId),
          ],
          isConfirmed: !answer.isFromCache,
          isLastPage: answer.data.length < limit,
        ),
        emptyMeaning: (answer) => answer.isFromCache
            ? EmptyMeaning.notLoaded
            : EmptyMeaning.reallyEmpty,
        grace: _grace,
      ).stream;

  // Écrit d'abord sur l'appareil : le cœur change tout de suite, même hors ligne.
  // Si le serveur refuse, on revient en arrière.
  @override
  Future<void> setFavorite({
    required String spotId,
    required String userId,
    required bool favorite,
  }) async {
    try {
      final before = await _local.favorite(spotId, userId).getSingleOrNull();
      if (favorite) {
        await _local.savePending(
          FavoriteRow(
            userId: userId,
            spotId: spotId,
            createdAtMicros: DateTime.now().microsecondsSinceEpoch,
          ),
        );
      } else {
        await _local.delete(spotId, userId);
      }
      await _write(
        () => favorite
            ? _remote.addFavorite(spotId, userId)
            : _remote.removeFavorite(spotId, userId),
        undo: () => before == null
            ? _local.delete(spotId, userId)
            : _local.save(before),
      );
    } on Object catch (e) {
      throw failureFrom(e);
    }
  }
}
