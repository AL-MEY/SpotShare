abstract interface class FavoriteRepository {
  Stream<bool> watchIsFavorite({
    required String spotId,
    required String userId,
  });

  Future<void> setFavorite({
    required String spotId,
    required String userId,
    required bool favorite,
  });
}
