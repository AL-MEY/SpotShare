import 'dart:async';

import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/pending_spot_repository.dart';

// File d'attente en mémoire.
class FakePendingSpotRepository implements PendingSpotRepository {
  FakePendingSpotRepository([List<PendingSpot> initial = const []])
    : _spots = [...initial];

  final List<PendingSpot> _spots;
  final _controller = StreamController<List<PendingSpot>>.broadcast();

  List<PendingSpot> get spots => List.unmodifiable(_spots);

  Future<void> dispose() => _controller.close();

  void _changed() => _controller.add(spots);

  @override
  Stream<List<PendingSpot>> watch() async* {
    yield spots;
    yield* _controller.stream;
  }

  @override
  Future<List<PendingSpot>> load() async => spots;

  @override
  Future<PendingSpot> add(PendingSpot spot) async {
    _spots.add(spot);
    _changed();
    return spot;
  }

  @override
  Future<void> update(PendingSpot spot) async {
    final index = _spots.indexWhere((s) => s.spotId == spot.spotId);
    if (index < 0) return;
    _spots[index] = spot;
    _changed();
  }

  @override
  Future<void> setStatus(String spotId, PendingSpotStatus status) async {
    final index = _spots.indexWhere((s) => s.spotId == spotId);
    if (index < 0) return;
    _spots[index] = _spots[index].copyWith(status: status);
    _changed();
  }

  @override
  Future<void> remove(String spotId) async {
    _spots.removeWhere((s) => s.spotId == spotId);
    _changed();
  }
}
