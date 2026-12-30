import 'dart:async';

import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';

class FakeSpotRepository implements SpotRepository {
  FakeSpotRepository({this.spot, List<Spot>? nearby, List<Spot>? recent})
    : nearby = nearby ?? [],
      recent = recent ?? [];

  Spot? spot;
  List<Spot> nearby;
  List<Spot> recent;
  Failure? failure;
  final requestedNearbyCenters = <GeoPosition>[];
  final requestedNearbyRadii = <double>[];
  final requestedRecentLimits = <int>[];
  final requestedAuthors = <String>[];
  final _spotController = StreamController<Spot>.broadcast();
  final _nearbyController = StreamController<List<Spot>>.broadcast();
  final _recentController = StreamController<List<Spot>>.broadcast();
  // Signale tout changement (spot, proches, récents) aux flux par auteur.
  final _changes = StreamController<void>.broadcast();

  Future<void> dispose() async {
    await _spotController.close();
    await _nearbyController.close();
    await _recentController.close();
    await _changes.close();
  }

  void emit(Spot spot) {
    this.spot = spot;
    _spotController.add(spot);
    _changes.add(null);
  }

  void emitNearby(List<Spot> spots) {
    nearby = spots;
    _nearbyController.add(spots);
    _changes.add(null);
  }

  void emitRecent(List<Spot> spots) {
    recent = spots;
    _recentController.add(spots);
    _changes.add(null);
  }

  // Pousse une erreur dans les flux ouverts.
  void emitFailure(Failure failure) {
    _spotController.addError(failure);
    _nearbyController.addError(failure);
    _recentController.addError(failure);
  }

  @override
  Stream<Spot> watchSpot(String spotId) async* {
    final failure = this.failure;
    if (failure != null) throw failure;
    final current = spot;
    if (current != null && current.id == spotId) yield current;
    yield* _spotController.stream.where((s) => s.id == spotId);
  }

  @override
  Stream<List<Spot>> watchRecentSpots({int limit = 20}) async* {
    requestedRecentLimits.add(limit);
    final failure = this.failure;
    if (failure != null) throw failure;
    yield recent;
    yield* _recentController.stream;
  }

  @override
  Stream<List<Spot>> watchSavedSpots({required int limit}) async* {
    List<Spot> saved() => [...nearby, ...recent].take(limit).toList();
    yield saved();
    yield* _changes.stream.map((_) => saved());
  }

  // Les spots connus (spot, proches, récents) de cet auteur, du plus récent au plus ancien.
  @override
  Stream<List<Spot>> watchSpotsByAuthor(
    String authorId, {
    int limit = 50,
  }) async* {
    requestedAuthors.add(authorId);
    final failure = this.failure;
    if (failure != null) throw failure;
    List<Spot> byAuthor() {
      final all = <String, Spot>{
        for (final s in [?spot, ...nearby, ...recent]) s.id: s,
      };
      return all.values.where((s) => s.authorId == authorId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    yield byAuthor();
    yield* _changes.stream.map((_) => byAuthor());
  }

  @override
  Stream<List<Spot>> watchNearbySpots(
    GeoPosition center, {
    double radiusInMeters = SpotRepository.defaultNearbyRadiusInMeters,
  }) async* {
    requestedNearbyCenters.add(center);
    requestedNearbyRadii.add(radiusInMeters);
    final failure = this.failure;
    if (failure != null) throw failure;
    yield nearby;
    yield* _nearbyController.stream;
  }
}
