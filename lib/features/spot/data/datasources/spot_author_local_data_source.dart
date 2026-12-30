import 'package:drift/drift.dart';
import 'package:spotshare/core/database/app_database.dart';

class SpotAuthorLocalDataSource {
  SpotAuthorLocalDataSource(this._database);

  final AppDatabase _database;

  $SpotAuthorsTable get _table => _database.spotAuthors;

  Selectable<SpotAuthorRow> author(String userId) =>
      _database.select(_table)..where((t) => t.id.equals(userId));

  Future<void> save(SpotAuthorRow author) =>
      _database.into(_table).insertOnConflictUpdate(author);

  Future<void> delete(String userId) =>
      (_database.delete(_table)..where((t) => t.id.equals(userId))).go();
}
