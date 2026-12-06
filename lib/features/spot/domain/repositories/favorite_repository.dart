abstract interface class FavoriteRepository {
  Stream<bool> watchIsFavorite({
    required String spotId,
    required String userId,
  });

  // Ids des spots mis en favori par [userId], du plus récent au plus ancien.
  Stream<List<String>> watchFavoriteSpotIds(String userId, {int limit = 50});

  Future<void> setFavorite({
    required String spotId,
    required String userId,
    required bool favorite,
  });
}
