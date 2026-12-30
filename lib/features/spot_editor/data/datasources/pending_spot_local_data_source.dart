import 'dart:io';

import 'package:drift/drift.dart';
import 'package:spotshare/core/database/app_database.dart';

// Seul fichier qui lit et écrit la file d'attente sur l'appareil :
// une ligne par spot dans la base, ses photos dans <documents>/pending_spots/<spotId>/.
class PendingSpotLocalDataSource {
  PendingSpotLocalDataSource(this._database, this._documentsDirectory);

  final AppDatabase _database;
  // Dossier « documents » de l'app : contrairement au cache, le système ne le vide pas.
  final Future<Directory> Function() _documentsDirectory;

  $PendingSpotsTable get _table => _database.pendingSpots;

  // Du plus ancien au plus récent ; à date égale, dans l'ordre d'ajout.
  SimpleSelectStatement<$PendingSpotsTable, PendingSpotRow> _oldestFirst() =>
      _database.select(_table)..orderBy([
        (t) => OrderingTerm.asc(t.queuedAtMillis),
        (t) => OrderingTerm.asc(t.rowId),
      ]);

  Stream<List<PendingSpotRow>> watch() => _oldestFirst().watch();

  Future<List<PendingSpotRow>> read() => _oldestFirst().get();

  Future<void> insert(PendingSpotRow spot) =>
      _database.into(_table).insertOnConflictUpdate(spot);

  Future<void> replace(PendingSpotRow spot) =>
      _database.update(_table).replace(spot);

  Future<void> setStatus(String spotId, String status) =>
      (_database.update(_table)..where((t) => t.spotId.equals(spotId))).write(
        PendingSpotsCompanion(status: Value(status)),
      );

  Future<void> delete(String spotId) =>
      (_database.delete(_table)..where((t) => t.spotId.equals(spotId))).go();

  // Dossier qui contient un dossier de photos par spot.
  Future<String> photosRoot() async =>
      '${(await _documentsDirectory()).path}/pending_spots';

  // Copie la photo dans le dossier du spot et renvoie son nouveau chemin.
  Future<String> keepPhoto({
    required String spotId,
    required int index,
    required String sourcePath,
  }) async {
    final folder = await Directory('${await photosRoot()}/$spotId')
        .create(recursive: true);
    final extension = sourcePath.split('.').last.toLowerCase();
    final copy = await File(sourcePath)
        .copy('${folder.path}/photo_$index.$extension');
    return copy.path;
  }

  Future<void> deletePhotos(String spotId) async {
    final folder = Directory('${await photosRoot()}/$spotId');
    if (folder.existsSync()) await folder.delete(recursive: true);
  }
}
