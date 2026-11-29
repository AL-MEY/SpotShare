import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/features/spot_editor/data/datasources/spot_editor_remote_data_source.dart';
import 'package:spotshare/features/spot_editor/data/mappers/spot_draft_mapper.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/spot_editor_repository.dart';

class FirebaseSpotEditorRepository implements SpotEditorRepository {
  // [now] : horloge remplaçable en test.
  FirebaseSpotEditorRepository(this._remote, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final SpotEditorRemoteDataSource _remote;
  final DateTime Function() _now;

  @override
  String newSpotId() => _remote.newSpotId();

  @override
  Future<bool> spotExists(String spotId) async {
    try {
      return await _remote.spotExists(spotId);
    } catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<void> createSpot(
    String spotId,
    SpotDraft draft, {
    required String authorId,
  }) async {
    try {
      // Noms fixes (photo_0, photo_1…) : rejouer le même envoi remplace les fichiers au lieu de les doubler.
      final urls = await _uploadPhotos(
        draft,
        authorId: authorId,
        spotId: spotId,
        prefix: 'photo',
      );
      await _remote.createSpot(
        spotId,
        draft.toWriteDto(urls),
        authorId: authorId,
      );
    } catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<void> updateSpot(
    String spotId,
    SpotDraft draft, {
    required String authorId,
  }) async {
    try {
      // Horodatage dans le nom : une nouvelle photo n'écrase jamais un fichier déjà publié.
      final urls = await _uploadPhotos(
        draft,
        authorId: authorId,
        spotId: spotId,
        prefix: 'photo_${_now().millisecondsSinceEpoch}',
      );
      await _remote.updateSpot(spotId, draft.toWriteDto(urls));
    } catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<void> deleteSpot(String spotId) async {
    try {
      await _remote.deleteSpot(spotId);
    } catch (e) {
      throw failureFrom(e);
    }
  }

  // Envoie les photos locales une par une et renvoie leur URL, par chemin de fichier.
  // Les médias déjà en ligne ne sont pas renvoyés.
  Future<Map<String, String>> _uploadPhotos(
    SpotDraft draft, {
    required String authorId,
    required String spotId,
    required String prefix,
  }) async {
    final urls = <String, String>{};
    for (final (index, media) in draft.media.indexed) {
      if (media is! LocalPhoto || urls.containsKey(media.path)) continue;
      urls[media.path] = await _remote.uploadPhoto(
        authorId: authorId,
        spotId: spotId,
        filePath: media.path,
        name: '${prefix}_$index',
      );
    }
    return urls;
  }
}
