import 'package:drift/drift.dart';
import 'package:spotshare/core/database/app_database.dart';

typedef _Scope = Expression<bool> Function($SpotsTable t);

// La copie des spots sur l'appareil : mêmes lectures que SpotRemoteDataSource, sans réseau.
class SpotLocalDataSource {
  SpotLocalDataSource(this._database);

  final AppDatabase _database;

  $SpotsTable get _table => _database.spots;

  Selectable<SpotRow> spot(String spotId) =>
      _database.select(_table)..where((t) => t.id.equals(spotId));

  Selectable<SpotRow> recentSpots(int limit, {String? authorId}) {
    final query = _database.select(_table)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAtMicros)])
      ..limit(limit);
    if (authorId != null) query.where((t) => t.authorId.equals(authorId));
    return query;
  }

  Selectable<SpotRow> spotsByGeohash(Set<String> prefixes) =>
      _database.select(_table)..where(
        (t) => Expression.or([for (final p in prefixes) t.geohash.like('$p%')]),
      );

  Future<void> saveSpot(SpotRow row) => _replace([row]);

  Future<void> deleteSpot(String spotId) =>
      (_database.delete(_table)..where((t) => t.id.equals(spotId))).go();

  // Une page confirmée par le serveur est exacte de son spot le plus récent au plus ancien :
  // un spot local de cette période absent de la page a été supprimé.
  Future<void> saveRecentSpots(
    List<SpotRow> rows, {
    required bool isConfirmed,
    required bool isLastPage,
    String? authorId,
  }) {
    if (!isConfirmed || (rows.isEmpty && !isLastPage)) return _replace(rows);
    return _replace(
      rows,
      deleteOthersIn: (t) => Expression.and([
        if (authorId != null) t.authorId.equals(authorId),
        if (!isLastPage)
          t.createdAtMicros.isBiggerThanValue(
            rows.map((r) => r.createdAtMicros).reduce((a, b) => a < b ? a : b),
          ),
      ]),
    );
  }

  // Une cellule confirmée et complète contient tous ses spots : les autres ont été supprimés ou déplacés.
  Future<void> saveCell(
    String prefix,
    List<SpotRow> rows, {
    required bool isComplete,
  }) => _replace(
    rows,
    deleteOthersIn: isComplete ? (t) => t.geohash.like('$prefix%') : null,
  );

  // N'écrit que ce qui a changé : chaque écriture fait relire tous les écrans ouverts.
  Future<void> _replace(List<SpotRow> rows, {_Scope? deleteOthersIn}) =>
      _database.transaction(() async {
        final ids = [for (final row in rows) row.id];
        if (deleteOthersIn != null) {
          await (_database.delete(
            _table,
          )..where((t) => deleteOthersIn(t) & t.id.isNotIn(ids))).go();
        }
        final known = await (_database.select(
          _table,
        )..where((t) => t.id.isIn(ids))).get();
        final unchanged = known.toSet();
        await _database.batch(
          (batch) => batch.insertAllOnConflictUpdate(_table, [
            for (final row in rows)
              if (!unchanged.contains(row)) row,
          ]),
        );
      });
}
