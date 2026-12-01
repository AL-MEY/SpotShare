import 'dart:async';

import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';

class FakeSpotRepository implements SpotRepository {
  FakeSpotRepository({this.spot, List<Spot>? nearby}) : nearby = nearby ?? [];

  Spot? spot;
  List<Spot> nearby;
  Failure? failure;
  final requestedNearbyCenters = <GeoPosition>[];
  final requestedNearbyRadii = <double>[];
  final _spotController = StreamController<Spot>.broadcast();
  final _nearbyController = StreamController<List<Spot>>.broadcast();

  Future<void> dispose() async {
    await _spotController.close();
    await _nearbyController.close();
  }

  void emit(Spot spot) {
    this.spot = spot;
    _spotController.add(spot);
  }

  void emitNearby(List<Spot> spots) {
    nearby = spots;
    _nearbyController.add(spots);
  }

  // Pousse une erreur dans les flux ouverts.
  void emitFailure(Failure failure) {
    _spotController.addError(failure);
    _nearbyController.addError(failure);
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
    final failure = this.failure;
    if (failure != null) throw failure;
    yield const [];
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
