import 'dart:async';

import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/domain/repositories/favorite_repository.dart';

class FakeFavoriteRepository implements FavoriteRepository {
  FakeFavoriteRepository([Set<String>? favorites])
    : favorites = favorites ?? {};

  final Set<String> favorites;
  Failure? failure;
  Completer<void>? gate;
  final writes = <({String spotId, bool favorite})>[];
  final _changes = StreamController<void>.broadcast();

  Future<void> dispose() => _changes.close();

  @override
  Stream<bool> watchIsFavorite({
    required String spotId,
    required String userId,
  }) async* {
    final failure = this.failure;
    if (failure != null) throw failure;
    yield favorites.contains(spotId);
    yield* _changes.stream.map((_) => favorites.contains(spotId));
  }

  @override
  Future<void> setFavorite({
    required String spotId,
    required String userId,
    required bool favorite,
  }) async {
    final failure = this.failure;
    if (failure != null) throw failure;
    await gate?.future;
    writes.add((spotId: spotId, favorite: favorite));
    favorite ? favorites.add(spotId) : favorites.remove(spotId);
    _changes.add(null);
  }
}
