import 'package:drift/drift.dart';
import 'package:spotshare/core/database/app_database.dart';

// La copie des favoris sur l'appareil : une ligne par couple utilisateur + spot.
class FavoriteLocalDataSource {
  FavoriteLocalDataSource(this._database);

  final AppDatabase _database;

  $FavoritesTable get _table => _database.favorites;

  Selectable<FavoriteRow> favorite(String spotId, String userId) =>
      _database.select(_table)
        ..where((t) => t.spotId.equals(spotId) & t.userId.equals(userId));

  // Du plus récent au plus ancien.
  Selectable<FavoriteRow> favoritesOf(String userId, int limit) =>
      _database.select(_table)
        ..where((t) => t.userId.equals(userId))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAtMicros)])
        ..limit(limit);

  Future<void> save(FavoriteRow row) =>
      _database.into(_table).insertOnConflictUpdate(row);

  // Favori en attente du serveur : s'il est déjà là, sa date locale est gardée.
  Future<void> savePending(FavoriteRow row) =>
      _database.into(_table).insert(row, mode: InsertMode.insertOrIgnore);

  Future<void> delete(String spotId, String userId) => (_database.delete(
    _table,
  )..where((t) => t.spotId.equals(spotId) & t.userId.equals(userId))).go();

  // Une liste confirmée par le serveur est exacte de son favori le plus récent au plus ancien :
  // un favori local de cette période absent de la liste a été retiré depuis un autre appareil.
  Future<void> saveFavoritesOf(
    String userId,
    List<FavoriteRow> rows, {
    required List<FavoriteRow> pending,
    required bool isConfirmed,
    required bool isLastPage,
  }) => _database.transaction(() async {
    if (isConfirmed && (rows.isNotEmpty || isLastPage)) {
      final delete = _database.delete(_table)
        ..where((t) => t.userId.equals(userId))
        ..where(
          (t) => t.spotId.isNotIn([
            for (final r in [...rows, ...pending]) r.spotId,
          ]),
        );
      if (!isLastPage) {
        final oldest = rows
            .map((r) => r.createdAtMicros)
            .reduce((a, b) => a < b ? a : b);
        delete.where((t) => t.createdAtMicros.isBiggerThanValue(oldest));
      }
      await delete.go();
    }
    await _database.batch(
      (batch) => batch
        ..insertAllOnConflictUpdate(_table, rows)
        ..insertAll(_table, pending, mode: InsertMode.insertOrIgnore),
    );
  });
}
