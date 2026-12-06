import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/features/spot/data/datasources/favorite_remote_data_source.dart';
import 'package:spotshare/features/spot/domain/repositories/favorite_repository.dart';

class FirebaseFavoriteRepository implements FavoriteRepository {
  const FirebaseFavoriteRepository(this._remote);

  final FavoriteRemoteDataSource _remote;

  @override
  Stream<bool> watchIsFavorite({
    required String spotId,
    required String userId,
  }) => _remote
      .watchIsFavorite(spotId, userId)
      .handleError((Object e) => throw failureFrom(e));

  @override
  Stream<List<String>> watchFavoriteSpotIds(String userId, {int limit = 50}) =>
      _remote
          .watchFavoriteSpotIds(userId, limit)
          .handleError((Object e) => throw failureFrom(e));

  @override
  Future<void> setFavorite({
    required String spotId,
    required String userId,
    required bool favorite,
  }) async {
    try {
      if (favorite) {
        await _remote.addFavorite(spotId, userId);
      } else {
        await _remote.removeFavorite(spotId, userId);
      }
    } on Object catch (e) {
      throw failureFrom(e);
    }
  }
}
