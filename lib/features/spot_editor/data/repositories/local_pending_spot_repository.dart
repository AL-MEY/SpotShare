import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/features/spot_editor/data/datasources/pending_spot_local_data_source.dart';
import 'package:spotshare/features/spot_editor/data/mappers/pending_spot_mapper.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/pending_spot_repository.dart';

class LocalPendingSpotRepository implements PendingSpotRepository {
  LocalPendingSpotRepository(this._local);

  final PendingSpotLocalDataSource _local;

  Future<List<PendingSpot>> _toEntities(List<PendingSpotRow> rows) async {
    final photosRoot = await _local.photosRoot();
    return [for (final row in rows) row.toEntity(photosRoot: photosRoot)];
  }

  // Drift relit la table et émet à chaque écriture : rien à prévenir à la main.
  @override
  Stream<List<PendingSpot>> watch() => _local
      .watch()
      .asyncMap(_toEntities)
      .handleError((Object e) => throw failureFrom(e));

  @override
  Future<List<PendingSpot>> load() async {
    try {
      return await _toEntities(await _local.read());
    } catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<PendingSpot> add(PendingSpot spot) async {
    try {
      // Les photos choisies sont dans le cache de l'app, que le système peut vider : on en garde une copie.
      final kept = <DraftMedia>[];
      for (final (index, media) in spot.draft.media.indexed) {
        if (media is! LocalPhoto) continue;
        final path = await _local.keepPhoto(
          spotId: spot.spotId,
          index: index,
          sourcePath: media.path,
        );
        kept.add(LocalPhoto(path));
      }
      final stored = spot.copyWith(draft: spot.draft.copyWith(media: kept));
      await _local.insert(stored.toRow());
      return stored;
    } catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<void> update(PendingSpot spot) async {
    try {
      await _local.replace(spot.toRow());
    } catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<void> setStatus(String spotId, PendingSpotStatus status) async {
    try {
      await _local.setStatus(spotId, status.name);
    } catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<void> remove(String spotId) async {
    try {
      await _local.delete(spotId);
      await _local.deletePhotos(spotId);
    } catch (e) {
      throw failureFrom(e);
    }
  }
}
