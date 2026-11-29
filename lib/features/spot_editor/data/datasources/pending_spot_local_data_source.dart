import 'dart:convert';
import 'dart:io';

import 'package:spotshare/features/spot_editor/data/models/pending_spot_dto.dart';

// Seul fichier qui lit et écrit la file d'attente sur l'appareil :
// <documents>/pending_spots/queue.json, et un dossier de photos par spot à côté.
class PendingSpotLocalDataSource {
  PendingSpotLocalDataSource(this._documentsDirectory);

  static const _folder = 'pending_spots';
  static const _queueFile = 'queue.json';

  // Dossier « documents » de l'app : contrairement au cache, le système ne le vide pas.
  final Future<Directory> Function() _documentsDirectory;

  Future<Directory> _root() async {
    final documents = await _documentsDirectory();
    return Directory('${documents.path}/$_folder').create(recursive: true);
  }

  Future<List<PendingSpotDto>> read() async {
    final root = await _root();
    final file = File('${root.path}/$_queueFile');
    if (!file.existsSync()) return [];
    try {
      final items = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [
        for (final item in items)
          PendingSpotDto.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException {
      // Fichier illisible : on repart d'une file vide plutôt que de bloquer l'app à chaque démarrage.
      return [];
    }
  }

  Future<void> write(List<PendingSpotDto> spots) async {
    final root = await _root();
    // Écrit à côté puis renomme : une app tuée en pleine écriture ne laisse pas un fichier coupé en deux.
    final temporary = File('${root.path}/$_queueFile.tmp');
    await temporary.writeAsString(
      jsonEncode([for (final spot in spots) spot.toJson()]),
      flush: true,
    );
    await temporary.rename('${root.path}/$_queueFile');
  }

  // Copie la photo dans le dossier du spot et renvoie son nouveau chemin.
  Future<String> keepPhoto({
    required String spotId,
    required int index,
    required String sourcePath,
  }) async {
    final root = await _root();
    final folder = await Directory('${root.path}/$spotId')
        .create(recursive: true);
    final extension = sourcePath.split('.').last.toLowerCase();
    final copy = await File(sourcePath)
        .copy('${folder.path}/photo_$index.$extension');
    return copy.path;
  }

  Future<void> deletePhotos(String spotId) async {
    final root = await _root();
    final folder = Directory('${root.path}/$spotId');
    if (folder.existsSync()) await folder.delete(recursive: true);
  }
}
