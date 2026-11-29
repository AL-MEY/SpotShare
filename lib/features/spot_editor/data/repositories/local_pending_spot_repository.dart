import 'dart:async';

import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/features/spot_editor/data/datasources/pending_spot_local_data_source.dart';
import 'package:spotshare/features/spot_editor/data/mappers/pending_spot_mapper.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/pending_spot_repository.dart';

class LocalPendingSpotRepository implements PendingSpotRepository {
  LocalPendingSpotRepository(this._local);

  final PendingSpotLocalDataSource _local;
  final _changes = StreamController<List<PendingSpot>>.broadcast();
  Future<void> _lastOperation = Future.value();

  // Une modification à la fois : chacune relit le fichier puis le réécrit, deux en parallèle se marcheraient dessus.
  Future<T> _oneAtATime<T>(Future<T> Function() operation) {
    final result = _lastOperation.then((_) => operation());
    _lastOperation = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  @override
  Stream<List<PendingSpot>> watch() async* {
    yield await load();
    yield* _changes.stream;
  }

  @override
  Future<List<PendingSpot>> load() async {
    try {
      return [for (final dto in await _local.read()) dto.toEntity()];
    } catch (e) {
      throw failureFrom(e);
    }
  }

  Future<void> _save(List<PendingSpot> spots) async {
    await _local.write([for (final spot in spots) spot.toDto()]);
    _changes.add(spots);
  }

  @override
  Future<PendingSpot> add(PendingSpot spot) => _oneAtATime(() async {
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
      await _save([...await load(), stored]);
      return stored;
    } catch (e) {
      throw failureFrom(e);
    }
  });

  @override
  Future<void> update(PendingSpot spot) => _oneAtATime(() async {
    try {
      await _save([
        for (final current in await load())
          current.spotId == spot.spotId ? spot : current,
      ]);
    } catch (e) {
      throw failureFrom(e);
    }
  });

  @override
  Future<void> setStatus(String spotId, PendingSpotStatus status) =>
      _oneAtATime(() async {
        try {
          await _save([
            for (final spot in await load())
              spot.spotId == spotId ? spot.copyWith(status: status) : spot,
          ]);
        } catch (e) {
          throw failureFrom(e);
        }
      });

  @override
  Future<void> remove(String spotId) => _oneAtATime(() async {
    try {
      await _save([
        for (final spot in await load())
          if (spot.spotId != spotId) spot,
      ]);
      await _local.deletePhotos(spotId);
    } catch (e) {
      throw failureFrom(e);
    }
  });
}
