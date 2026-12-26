import 'dart:async';

import 'package:spotshare/features/map/domain/entities/map_zone.dart';
import 'package:spotshare/features/map/domain/repositories/map_zone_repository.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

// Zones en mémoire. Le test fait avancer le téléchargement avec [progress].
class FakeMapZoneRepository implements MapZoneRepository {
  FakeMapZoneRepository([List<MapZone> initial = const []])
    : _zones = [...initial];

  final List<MapZone> _zones;
  final progress = StreamController<double>();
  final requested =
      <({String name, GeoPosition center, double radiusInMeters})>[];

  // Fin du téléchargement. Rien à attendre : sans écran à l'écoute, close() ne répondrait jamais.
  void finish() => unawaited(progress.close());

  @override
  Future<List<MapZone>> zones() async => [..._zones];

  @override
  Stream<double> download({
    required String name,
    required GeoPosition center,
    required double radiusInMeters,
  }) async* {
    requested.add((name: name, center: center, radiusInMeters: radiusInMeters));
    await for (final value in progress.stream) {
      yield value;
    }
    _zones.insert(
      0,
      MapZone(
        id: _zones.length + 1,
        name: name,
        center: center,
        radiusInMeters: radiusInMeters,
        sizeInBytes: 21400000,
        downloadedAt: DateTime(2026, 12, 26),
      ),
    );
  }

  @override
  Future<void> delete(int id) async => _zones.removeWhere((z) => z.id == id);
}
